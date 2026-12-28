#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show: oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let has(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let S(k)=slots.at(k,default:[])
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
 set par(leading:5pt,spacing:5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set heading(numbering:(..parts)=>{
  let n=parts.pos()
  if n.len()==1{str(calc.max(0,n.first()-1))}
  else if n.len()==2{(str(calc.max(1,n.first()-1)),str(n.last())).join("．")}
  else if n.len()==3{((calc.max(1,n.first()-1),)+n.slice(1)).map(str).join(".")}
  else if n.len()==4{"（"+str(n.last())+"）"}
  else{numbering("①",n.last())}
 })
 show heading:it=>block(sticky:true,above:if it.level==1{10pt}else{7pt},below:5pt,text(font:zh-sans,weight:"bold",if it.level==1 and it.body==[结语]{it.body}else{it}))
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.caption:set align(center)
 let header(t,sz:17pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,above:4pt,below:7pt,t))
 }
 let field(label,v)=if has(v){block(above:4pt,below:4pt,[#strong(label)#v])}
 let section(t)=block(sticky:true,above:10pt,below:5pt,text(font:zh-sans,weight:"bold",t))
 let nt=<rils-ordinary-note>
 set footnote.entry(separator:none,clearance:0pt,gap:0pt)
 show footnote.entry: it=>if it.note.numbering=="*"{
  block(above:7pt,below:1pt,text(size:9pt,[#("* ")#it.note.body]))
 }
 {
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  header([#meta.title#if named and has(f("funding")){footnote(numbering:"*",f("funding"))}])
  if authors.len()>0{align(center,authors.map(a=>a.name).join("　"))}
  if has(f("title_en")){header(f("title_en"),sz:13pt,face:latin-serif)}
  let en=authors.map(a=>a.at("name_en",default:none)).filter(has)
  if en.len()>0{align(center,text(font:latin-serif,en.join(", ")))}
  v(7pt)
  field("[摘要] ",S("abstract"))
  if meta.keywords_list.len()>0{field("[关键词] ",meta.keywords_list.join("；"))}
  field("Abstract: ",S("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
 }
 {
  show footnote:it=>{
   [#metadata(it.body)#nt]
   context {
    let p=query(nt).map(n=>n.value).dedup().position(n=>n==it.body)
    if p!=none{super([#if (slots.at("bibliography",default:none) not in (none,[],[ ])){[注]}#(p+1)])}
   }
  }
  slots.body
  if has(S("appendix")){
    let app-label = [附录]
    let app = S("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
 }
 {
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  context {
   let notes=query(nt).map(n=>n.value).dedup()
   if notes.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])){
    section[注释]
    for (i,n) in notes.enumerate(){
     block(above:3pt,below:3pt,[#if (slots.at("bibliography",default:none) not in (none,[],[ ])){[注]}#("["+str(i+1)+"] ")#n])
    }
    if (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
   }
  }
  if named{
   if has(f("bio")){field("作者简介：",f("bio"))}
   else if authors.any(a=>a.affiliation_list.len()>0){
    field("作者简介：",authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}]).join("；"))
   }
   field("邮编及详细通信地址：",f("contact"))
   field("电话：",f("phone"))
   field("电子邮箱：",f("email"))
   field("定稿日期：",f("final_date"))
   if has(S("acknowledgements")){S("acknowledgements")}
  }
 }
}
