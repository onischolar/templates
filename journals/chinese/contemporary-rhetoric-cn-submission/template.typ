#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let auth=if meta.is_blind{()}else{meta.authors}
 let ok(v)=v!=none and v!="" and v!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let centerline(v,sz,face,above:0pt,below:0pt,bold:false)={
  set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt,justify:false)
  block(width:100%,sticky:true,above:above,below:below,
    align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)))
 }
 let units(a)=a.affiliation_list.map(x=>x.name).filter(ok).dedup()
 let by-author=auth.map(units).filter(x=>x.len()>0).dedup(key:x=>x.sorted())
 let cn-unit=by-author.map(x=>x.join("；")).join(" / ")
 let circ(n)=numbering("①",n)
 set document(title:meta.title,author:auth.map(x=>x.name))
 set page(paper:"a4",margin:(x:88pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
 set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
 show footnote.entry:e=>if e.note.numbering=="*"{
  block(width:100%,above:7pt,{line(length:28%,stroke:.4pt);v(4.2pt);par([#"*"#h(.45em)#e.note.body])})
 }
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 let num(..n)={
  let v=n.pos()
  if v.len()==1{numbering("一、",v.first())}
  else if v.len()==2{numbering("1.",v.last())}
  else if v.len()==3{numbering("1.1",v.at(1),v.last())}
  else{numbering("1）",v.last())}
 }
 set heading(numbering:num)
 show heading:h=>block(width:100%,sticky:true,above:9pt,below:6pt,[
  #set par(first-line-indent:0pt,justify:false)
  #set align(if h.level==1{center}else{left})
  #text(font:if h.level<=2{zh-sans}else{zh-serif},size:if h.level==1{12pt}else{10.5pt},weight:if h.level<=2{"bold"}else{"regular"},h)
 ])
 show quote.where(block:true):q=>{
  set text(font:zh-kai)
  set par(first-line-indent:(amount:21pt,all:true),hanging-indent:21pt)
  block(width:100%,above:4.6pt,below:4.6pt,par(q.body))
 }
 set enum(numbering:(..p)=>if p.pos().len()==1{numbering("（a）",p.pos().last())}else{circ(p.pos().last())})
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):t=>if t.caption!=none{
  block(width:100%,breakable:true,t.body)
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  context block(width:100%,above:4pt,align(center,text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt,[
   表#if t.numbering!=none{numbering(t.numbering,..t.caption.counter.at(t.location()))}：#t.caption.body
  ])))
 }else{t}
 set figure.caption(separator:[：])
 show figure.caption:set text(font:zh-kai,weight:"regular",size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 show figure.caption:set align(center)
 set table(stroke:none,inset:(x:3pt,y:3pt))
 show table.cell:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
 show table:t=>{
  show emph:e=>text(font:zh-kai,style:"normal",e.body)
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.6pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.6pt))
  }else{t}
 }
 let title-note=if meta.is_blind{[]}else{(m("funding"),s("acknowledgements")).filter(ok).map(v=>[#v]).join(linebreak())}
 v(92pt)
 centerline([#meta.title#if ok(title-note){footnote(numbering:"*",title-note)}],22pt,zh-sans,bold:true,below:24pt)
 if ok(m("subtitle")){centerline(m("subtitle"),16pt,zh-kai,below:12pt)}
 if auth.len()>0{centerline(auth.map(x=>x.name).join("　"),14pt,zh-kai,below:27pt)}
 if ok(cn-unit){centerline([（#cn-unit）],10.5pt,zh-kai,below:27pt)}
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,inset:(x:18pt),above:4.6pt,below:14pt,{
   set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:18pt,all:true),leading:5.45pt,spacing:5.45pt)
   if ok(s("abstract")){par([#text(font:zh-sans,weight:"bold")[提#h(1em)要]#h(1em)#s("abstract")])}
   if meta.keywords_list.len()>0{par([#text(font:zh-sans,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")])}
  })
 }
 let ec=counter("cr-end")
 {
  show footnote:v=>{
   ec.step()
   context {
    let n=ec.get().first()
    [#metadata((n,v.body)) <cr-endnote>#super(circ(n))]
   }
  }
  slots.body
  if ok(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
 let term(v)=block(sticky:true,width:100%,above:9pt,below:4pt,{
  set par(first-line-indent:0pt,justify:false)
  text(font:zh-sans,weight:"bold",size:9pt,v)
 })
 context {
  let notes=query(<cr-endnote>)
  if notes.len()>0{
   term([注#h(2em)释])
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,hanging-indent:9pt,leading:5.45pt,spacing:5.45pt)
   for entry in notes{
    let (n,b)=entry.value
    par([#circ(n)#h(.4em)#b])
   }
  }
 }
 if slots.at("bibliography",default:none) not in (none,[]){
  term([参考文献])
  set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.45pt,spacing:5.45pt)
  slots.bibliography
 }
 let auth-en=auth.map(x=>x.at("name_en",default:none)).filter(ok)
 if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  if ok(m("title_en")){centerline(m("title_en"),14pt,latin-serif,above:12pt,below:6pt,bold:true)}
  if auth-en.len()>0{centerline(auth-en.join(", "),10.5pt,latin-serif,below:5pt)}
  set text(font:latin-serif,lang:"en",size:10.5pt)
  set par(first-line-indent:0pt)
  if ok(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
 }
}
