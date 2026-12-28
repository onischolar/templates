#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let units=people.map(aff).flatten().map(u=>u.name).filter(ok).dedup()
 let translated(u)=people.map(aff).flatten().filter(r=>r.name==u).map(r=>r.at("name_en",default:none)).find(ok)
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 let basis=(latin-serif,zh-serif).flatten()
 let hei=latin-serif.slice(0,2)+zh-sans
 let foot-data=(("基金项目：","funding"),("作者简介：","author_biography")).filter(((_,k))=>named and ok(m(k)))
 let count-label(k,v)=if ok(v){block(width:100%,above:0pt,below:0pt,[#k#v])}
 let author-lines(en:false)={
  let key=if en{"name_en"}else{"name"}
  let authors=people.filter(a=>ok(a.at(key,default:none)))
  if authors.len()>0{
   align(center,text(font:if en{latin-serif}else{zh-kai},size:14pt,top-edge:14pt,bottom-edge:0pt,authors.map(a=>{
    let nums=aff(a).map(u=>u.name).filter(u=>u in units and (not en or ok(translated(u)))).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.at(key)#if units.len()>1 and nums.len()>0{super(nums.join(","))}]
   }).join(if en{", "}else{"，"})))
   let rows=units.enumerate().map(((i,u))=>{
    let row=if en{translated(u)}else{u}
    if ok(row){[#if units.len()>1{str(i+1)+"．"}#row]}
   }).filter(ok)
   if rows.len()>0{
    align(center,text(size:10.5pt,[#if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]}#if not en and foot-data.len()>0{footnote(numbering:(n)=>[],foot-data.map(((k,v))=>[#strong(k)#m(v)]).join(linebreak()))}]))
   }
  }
 }
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:20mm,header:none,footer:none,numbering:none)
 set text(font:basis,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.5pt,spacing:5.5pt)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35mm,stroke:.45pt),clearance:9pt,gap:3pt)
 show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 set heading(numbering:(..n)=>{
  let a=n.pos()
  if a.len()==3{[（#str(a.last()).clusters().map(c=>"０１２３４５６７８９".clusters().at(int(c))).join()）]}else{numbering(if a.len()==1{"一、"}else if a.len()==2{"1."}else{"（a）"},a.last())}
 })
 show heading:it=>context{
  set par(first-line-indent:0pt,justify:false)
  let top=it.level==1
  let size=if top{14pt}else{10.5pt}
  set text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt)
  block(width:100%,sticky:true,above:if top{16pt}else{5.5pt},below:if top{16pt}else{5.5pt},align(if top{center}else{left},[
   #if not top{h(21pt)}#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body
  ]))
 }
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(9pt))
 show figure.caption:set text(font:basis,size:9pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,[
   #text(font:hei,size:22pt,top-edge:22pt,bottom-edge:0pt,weight:"bold",meta.title)
   #if foot-data.len()>0 and units.len()==0{footnote(numbering:(n)=>[],foot-data.map(((k,v))=>[#strong(k)#m(v)]).join(linebreak()))}
  ]))
  author-lines()
  set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
  count-label("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{count-label("关键词：",meta.keywords_list.join("；"))}
 }
 counter(footnote).update(0)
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
 {
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]){
   set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
   section[参考文献]
   { {set par(first-line-indent:0pt);slots.at("bib_manual",default:none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
  }
  if ok(m("title_en")){align(center,block(sticky:true,above:8pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
  author-lines(en:true)
  count-label("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{count-label("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
