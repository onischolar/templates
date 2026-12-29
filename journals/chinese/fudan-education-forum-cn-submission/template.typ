#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

 show: oni-academic-defaults.with(continued:(page,last)=>context {
  if page>0 {
   let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
   if f!=none and f.caption!=none and f.numbering!=none {
    block(width:100%,inset:(bottom:5pt),align(center,text(size:10.5pt,[续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))])))
   }
  }
 })
 set footnote.entry(separator:none,clearance:0pt,gap:0pt)
 show footnote.entry:it=>none
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let tr(v)={
  let e=units.find(u=>u.name==v and present(u.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let authors(en:false)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   align(center,block(above:5pt,below:7pt,rows.map(x=>{
    let nums=x.affiliation_list.map(z=>z.name).dedup().filter(z=>z in listed and (not en or tr(z)!=none)).map(z=>str(listed.position(c=>c==z)+1))
    [#x.at(field)#if listed.len()>1 and nums.len()>0{super(nums.join(","))}]
   }).join(if en{", "}else{"，"})))
   let output=listed.enumerate().map(((i,x))=>{
    let label=if en{tr(x)}else{x}
    if present(label) and x in active{[#if listed.len()>1{[#(i+1). ]}#label]}
   }).filter(x=>x!=none)
   if output.len()>0{align(center,block(above:0pt,below:8pt,if en{[(#output.join("; "))]}else{[（#output.join("；")）]}))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set columns(gutter:6mm)
 set page(columns:2,paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:2em,all:true))
 set heading(numbering:(..p)=>{
  let n=p.pos()
  if n.len()==1{if f("chapters")!="plain"{numbering("一、",n.last())}}
  else{numbering(("（一）","1","（1）","1）").at(calc.min(n.len()-2,3)),n.last())}
 })
 show heading:it=>{
  let b=block(sticky:true,above:if it.level==1{9pt}else{5pt},below:5pt,
   text(font:zh-sans,weight:"bold",it))
  if it.level==1{align(center,b)}else{b}
 }
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 set table(stroke: (_,y)=>if y==0{(top:.75pt,bottom:.45pt)})
 let full-title(t,sz:18pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let front={
 {
  set par(leading:3.5pt,spacing:3.5pt,first-line-indent:0pt,justify:false)
  full-title(meta.title)
  if present(f("subtitle")){full-title(f("subtitle"),sz:13pt)}
  authors()
  if present(slot("abstract")){set text(font:zh-kai);field("摘要：",slot("abstract"))}
  if meta.keywords_list.len()>0{
   set text(font:zh-sans,size:10pt)
   field("关键词：",meta.keywords_list.join("；"))
  }
  if present(f("title_en")){full-title(f("title_en"),sz:12pt,face:latin-serif)}
  authors(en:true)
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{set text(size:10pt);field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 }
 context{
  if measure(front,width:451.3pt).height+16pt>697.9pt{
   set page(columns:1)
   front
   set page(columns:2)
  }else{place(top,scope:"parent",float:true,clearance:8pt,front)}
 }
 let nt=<fef-note>
 let nota(i)=if i<=20{str.from-unicode(0x245f+i)}else{"("+str(i)+")"}
 {
  {
  show footnote:it=>{
   [#metadata(it.body)#nt]
   context{
    let p=query(selector(nt).before(here())).len()
    if p>0{super(nota(p))}
   }
  }
  show figure.where(kind:table): t=>{
    if t.scope=="parent" and t.placement!=none{
      show footnote: n=>context super(numbering(n.numbering,..counter(footnote).at(n.location())))
      t
    }else{t}
  }
  slots.body
  if present(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
  if named and present(slot("acknowledgements")){
   set text(font:zh-kai)
   field("致谢：",slot("acknowledgements"))
  }
 }
 {
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,hanging-indent:1em)
  context {
   let n=query(nt).map(x=>x.value)
   if n.len()>0{H[注释];for (j,v) in n.enumerate(){block(above:4pt,below:4pt,[#nota(j+1) #v])}}
  }
  if slots.at("bibliography",default:none) not in (none,[]){
   H[参考文献]
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   render-bib(slots.bibliography)
  }
 }
 if named and ("received","funding","bio").any(k=>present(f(k))){
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  v(6pt)
  line(length:10em,stroke:.45pt)
  field("收稿日期：",f("received"))
  field("基金项目：",f("funding"))
  field("作者简介：",f("bio"))
 }
}
}
