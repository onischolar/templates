#import "/__oni__/bib.typ": render-bib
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
 let fund=named and ok(m("funding"))
 let field(k,v)=if ok(v){block(width:100%,above:4pt,below:4pt,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:12pt,below:6pt,text(font:zh-strong,weight:"bold",x))
 let note=<jhlt-explanatory-note>
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 set heading(numbering:(..n)=>{
  let a=n.pos()
  numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1."}else{"（1）"},a.last())
 })
 show heading:set par(first-line-indent:0pt)
 show heading:set block(sticky:true,above:10pt,below:6pt)
 show heading:set text(font:zh-strong,weight:"bold")
 set footnote.entry(separator:none,clearance:10pt,gap:2pt)
 show footnote.entry:f=>if f.note.numbering=="*"{
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  block(above:0pt,below:0pt,{line(length:34mm,stroke:.45pt);v(4pt);text(size:9.5pt,[\*基金项目：#f.note.body])})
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
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,[
   #text(font:zh-strong,size:19pt,weight:"bold",meta.title)#if fund{footnote(numbering:"*",m("funding"))}
  ]))
  if people.len()>0{
   align(center,people.map(a=>{
    let ids=aff(a).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
   }).join("，"))
   if units.len()>0{
    let rows=units.enumerate().map(((i,u))=>[#if units.len()>1{super(str(i+1));h(.2em)}#u])
    align(center,[（#rows.join("；")）])
   }
  }
  field("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
 }
 v(8pt)
 {
  show footnote:n=>context{
   let i=query(selector(note).before(here(),inclusive:false)).len()+1
   [#metadata(n.body)#note#super(link(label("jhlt-note-"+str(i)),numbering("(1)",i)))]
  }
  slots.body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if ok(s("appendix")){ render-appendix(s("appendix")) }
 }
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if named and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  context{
   let ns=query(note)
   if ns.len()>0{
    section[注释]
    for (i,n) in ns.enumerate(){
     [#block(width:100%,above:0pt,below:6pt,breakable:true,[#link(n.location(),numbering("(1)",i+1))#h(.5em)#n.value])#label("jhlt-note-"+str(i+1))]
    }
   }
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section[参考文献];({render-bib((slots.at("bib_manual", default: none)));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
  if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
   v(8pt)
   if ok(m("title_en")){align(center,block(sticky:true,below:6pt,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))))}
   field("Abstract: ",s("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if named{
   field("作者简介：",m("author_biography"))
   field("联系地址：",m("contact_address"))
   field("电子邮箱：",m("contact_email"))
   field("联系电话：",m("contact_phone"))
  }
 }
}
