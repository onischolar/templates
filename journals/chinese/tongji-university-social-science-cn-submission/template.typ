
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
 let records=people.map(aff).flatten().filter(u=>ok(u.name))
 let units=records.map(u=>u.name).dedup()
 let tr(u)=records.filter(x=>x.name==u).map(x=>x.at("name_en",default:none)).find(ok)
 let names(en:false)={
  let k=if en{"name_en"}else{"name"}
  let xs=people.filter(a=>ok(a.at(k,default:none)))
  if xs.len()>0{
   let byline=xs.map(a=>{
    let ids=aff(a).map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none)).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.at(k)#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
   }).join(if en{", "}else{"，"})
   align(center,byline)
   let addresses=units.enumerate().map(((i,n))=>{
    let address=if en{tr(n)}else{n}
    if ok(address){[#if units.len()>1{super(str(i+1));h(.2em)}#address]}
   }).filter(ok)
   if addresses.len()>0{align(center,if en{[(#addresses.join("; "))]}else{[（#addresses.join("；")）]})}
  }
 }
 let field(k,v)=if ok(v){block(width:100%,above:4pt,below:4pt,[#strong(k)#v])}
 let title(x,n)=align(center,block(sticky:true,above:8pt,below:7pt,text(size:n,weight:"bold",x)))
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 let cjk=(latin-serif,zh-serif).flatten()
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:cjk,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35mm,stroke:.45pt),clearance:10pt,gap:3pt)
 show footnote.entry:set text(font:cjk,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set heading(numbering:(..n)=>{
  let a=n.pos();let i=a.last()
  numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1."}else if a.len()==4{"（1）"}else{"①"},i)
 })
 show heading:it=>context{
  set par(first-line-indent:0pt,justify:false)
  let size=if it.level==1{14pt}else{12pt}
  set text(size:size,weight:if it.level<=2{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
  block(sticky:true,above:10pt,below:6pt,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body])
 }
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  field("拟投栏目：",m("submission_section"))
  title(meta.title,19pt)
  names()
  field("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if named{field("作者简介：",m("author_biography"))}
  if ok(m("title_en")){title(m("title_en"),14pt)}
  names(en:true)
  field("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  if named{
   field("基金项目：",m("funding"))
   field("作者联系方式：",m("author_contacts"))
  }
 }
 v(8pt)
 slots.body
 if ok(s("appendix")){render-appendix(s("appendix"))}
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]){section[参考文献];{ {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}}
 }
}
