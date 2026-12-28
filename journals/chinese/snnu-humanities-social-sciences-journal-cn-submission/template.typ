#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let rs=people.map(aff).flatten().filter(u=>ok(u.name))
 let units=rs.map(u=>u.name).dedup()
 let translate(u)=rs.filter(r=>r.name==u).map(u=>u.at("name_en",default:none)).find(ok)
 let group(en:false)={
  let key=if en{"name_en"}else{"name"}
  let n=people.filter(a=>ok(a.at(key,default:none)))
  if n.len()>0{
   let ns=n.map(a=>{
    let ids=aff(a).map(u=>u.name).filter(u=>u in units and (not en or translate(u)!=none)).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.at(key)#if ids.len()>0 and units.len()>1{super(ids.join(","))}]
   }).join(if en{", "}else{"，"})
   align(center,[#ns#if not en and named and ok(m("author_note")){footnote(m("author_note"))}])
   let rows=units.enumerate().map(((i,u))=>{
    let value=if en{translate(u)}else{u}
    if ok(value){[#if units.len()>1{super(str(i+1));h(.2em)}#value]}
   }).filter(ok)
   if rows.len()>0{align(center,if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]})}
  }
 }
 let field(k,v)=if ok(v){block(width:100%,above:4pt,below:4pt,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:13pt,below:6pt,text(font:zh-strong,weight:"bold",x))
 let title-notes=(("","title_note"),("基金项目：","funding")).filter(((_,k))=>named and ok(m(k))).map(((t,k))=>[#t#m(k)])
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set footnote(numbering:"（1）")
 set footnote.entry(separator:line(length:34mm,stroke:.45pt),clearance:10pt,gap:3pt)
 show footnote.entry:set text(font:zh-serif,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set heading(numbering:(..n)=>{
  let a=n.pos()
  numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1."}else{"（1）"},a.last())
 })
 show heading:set par(first-line-indent:0pt)
 show heading:set block(sticky:true,above:10pt,below:6pt)
 show heading:set text(font:zh-strong,weight:"bold")
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 show figure.caption:set align(center)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,[
   #text(size:19pt,font:zh-strong,weight:"bold",meta.title)#if title-notes.len()>0{footnote(title-notes.join(linebreak()))}
  ]))
  group()
  if named and ok(m("correspondence_address")){align(center,m("correspondence_address"))}
  if named{field("作者简介：",m("author_biography"))}
  field("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  field("中图分类号：",m("clc"))
 }
 v(8pt)
 slots.body
 if ok(s("appendix")){render-appendix(s("appendix"))}
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
   section[\[参考文献\]]
   slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries)
  }
  if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
   v(8pt)
   if ok(m("title_en")){align(center,block(sticky:true,below:6pt,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))))}
   group(en:true)
   field("Abstract: ",s("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
 }
}
