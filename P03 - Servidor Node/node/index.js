import express from 'express'
//import mongoose from 'mongoose'

// const Animal = mongoose.model('Animal', new mongoose.Schema({
//   tipo: String,
//   estado: String,
// }))

const app = express()

//mongoose.connect('mongodb://usuario:password@servidor:puerto/miapp?authSource=admin')

app.get('/', async (_req, res) => {
  console.log('listando...')
  //const animales = await Animal.find();
  return res.send("Hola mundo, cambiado")
})

app.get('/alumno/:id', async (_req, res) => {
  const id = _req.params.id;
  console.log(`consultando alumno ${id}`)
  return res.send(`alumno favorito ${id}`)
})


app.get('/random', async (_req, res) => {
  let random = Math.floor(Math.random() * 100) + 1;
  console.log(`calculando ...`)
  return res.send(`numero random: ${random}`)
})

app.get('/date/:id', async (_req, res) => {
   let date = new Date();
   return res.send(`${date.toLocaleDateString("es-ES")}`)
})

app.get('/examenes/:id', async (_req, res) => {
  let id = _req.params.id;
  switch (id) {
    case 1:
      new Date("2026-11-20T20:25:00")
      return res.send(`${date.toLocaleDateString("es-ES")}`)
      break;
    case 2:
      new Date("2026-11-23T20:25:00")
      return res.send(`${date.toLocaleDateString("es-ES")}`)
      break;
    case 3:
      return res.send(`${new Date("2026-12-02T20:25:00").toLocaleDateString("es-ES")}`)
      break;
    default:
      return res.send(`no existe este examen`)
      break;
  }
  console.log(`calculando ...`)
  return res.send(`alumno favorito ${id}`)
})

// app.get('/examenes/:id', async (_req, res) => {
//   const id = _req.params.id;
//   console.log(`calculando ...`)
//   return res.send(`alumno favorito ${id}`)
// })

app.get('/suma', async (_req, res) => {
  let op1 = _req.params.id);
  let op2 = _req.params.id;
  var res = op1 + op2;
  console.log(`sumando ${op1} + ${op2} ...`)
  return res.send(`{op1} + ${op2} = ${res}`)
})

app.get('/resta/:id', async (_req, res) => {
  const id = _req.params.id;
  console.log(`consultando alumno ${id}`)
  return res.send(`alumno favorito ${id}`)
})

app.get('/comparar', async (_req, res) => {
  let txt1 = _req.params.id;
  let txt2 = _req.params.id;
  if (txt1 == txt2){
    res.send(`los textos son iguales`)
  }
  else{
    res.send(`los textos son distintos`)
  }
})
// app.get('/crear', async (_req, res) => {
//   console.log('creando...')
//   await Animal.create({ tipo: 'animalico', estado: 'Feliz' })
//   return res.send('ok')
// })

app.listen(3000, () => console.log('listening...'))