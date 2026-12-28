#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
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
 let authors(en:false,note:none)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   align(center,block(above:0pt,below:0pt,text(size:12pt,rows.map(x=>{
    let nums=x.affiliation_list.map(z=>z.name).dedup().filter(z=>z in listed and (not en or tr(z)!=none)).map(z=>str(listed.position(c=>c==z)+1))
    [#x.at(field)#if listed.len()>1 and nums.len()>0{super(nums.join(","))}]
   }).join(if en{", "}else{"　"})+if note!=none{footnote(numbering:n=>[ #h(0pt)],note)})))
   let output=listed.enumerate().map(((i,x))=>{
    let label=if en{tr(x)}else{x}
    if present(label) and x in active{[#if listed.len()>1{[#(i+1). ]}#label]}
   }).filter(x=>x!=none)
   if output.len()>0{align(center,block(above:0pt,below:8pt,if en{[(#output.join("; "))]}else{[（#output.join("；")）]}))}
  }
 }
 let field(label,v)=if present(v){par([#text(font:zh-sans,weight:"bold",label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:counter(footnote).update(0),footer-descent:4.5mm,numbering:"1",number-align:center)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:6.1pt,spacing:6.1pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:6.1pt,spacing:6.1pt,first-line-indent:0pt)
 set heading(numbering:(..p)=>{
  let a=p.pos(); let n=a.last()
  numbering(("一、","（一）","1.","（1）").at(calc.min(a.len()-1,3)),n)
 })
 show heading:it=>{
  if it.level==1{
   context {
    let title=if it.numbering==none{it.body}else{[#counter(heading).display(it.numbering)#it.body]}
    block(width:100%,sticky:true,above:12.1pt,below:12.1pt,align(center,text(font:zh-kai,size:14pt,weight:"bold",title)))
   }
  }else if it.level==4{
   context [#counter(heading).display(it.numbering) #it.body]
  }else{
   block(sticky:true,above:6.1pt,below:6.1pt,[#h(2em)#text(size:10.5pt,weight:"bold",it)])
  }
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(2em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 set figure(gap:8pt)
 show figure: set block(above:16.6pt,below:16.6pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:9pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:18pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 full-title(meta.title)
 if present(f("subtitle")){full-title([——#f("subtitle")],sz:14pt,face:zh-serif)}
 if named and a.len()>0{
  v(16.6pt)
  let note=if present(f("funding")) or present(f("bio")) or present(slot("acknowledgements")){
   [
    #if present(f("funding")){field("基金资助：",f("funding"))}
    #if present(f("bio")){field("作者简介：",f("bio"))}
    #if present(slot("acknowledgements")){field("致谢：",slot("acknowledgements"))}
   ]
  }
  authors(note:note)
  if note!=none{counter(footnote).update(0)}
  v(16.6pt)
 }
 field("内容提要：",slot("abstract"))
 if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
 let blocks=slots.body.fields().at("children",default:())
 if blocks.len()==0{slots.body}else{
  let pending=false
  for (i,x) in blocks.enumerate(){
   if pending and x.func()==parbreak{
    let next=blocks.slice(i+1).find(y=>repr(y.func()) not in ("metadata","context","space"))
    if next!=none and repr(next.func()) in ("text","strong","emph","ref","link","styled","sequence"){h(.35em)}else{x}
    pending=false
   }else{
    x
    if repr(x.func()) not in ("metadata","context","space"){
     pending=x.func()==heading and x.fields().at("depth",default:1)==4
    }
   }
  }
 }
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
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  H[参考文献：]
  set par(first-line-indent:0pt,hanging-indent:0pt)
  {set par(first-line-indent:0pt,hanging-indent:0pt);(slots.at("bib_manual", default: none))}
  for (j,e) in (if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))}).enumerate(){
   block(width:100%,breakable:true,below:6.1pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    [#if e.label!=none{[#e.label ]}else{("["+str(j+1)+"] ")}#e.body]
   })
  }
 }
 {
  set text(font:latin-serif,lang:"en")
  if present(f("title_en")){v(16.6pt);full-title(f("title_en"),sz:14pt,face:latin-serif)}
  if named{authors(en:true)}
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Key Words: ",meta.keywords_en_list.join("; "))}
 }
}
