#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let signed=not meta.is_blind
 let authors=if signed{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let affname(u,en)=u.at(if en {"name_en"}else{"name"},default:none)
 let names(en)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:none)).filter(ok)
 let records=authors.map(aff).flatten().filter(u=>ok(affname(u,false)))
 let keys=records.map(u=>u.name).dedup()
 let name-row(en)=authors.map(a=>{
  let n=a.at(if en{"name_en"}else{"name"},default:none)
  if ok(n){
   let ids=aff(a).filter(u=>ok(affname(u,false)) and (not en or records.any(r=>r.name==u.name and ok(affname(r,true))))).map(u=>keys.position(k=>k==u.name)+1).dedup()
   [#n#if keys.len()>1 and ids.len()>0{super(ids.map(str).join(","))}]
  }
 }).filter(ok).join(if en{", "}else{"　"})
 let unit-row(en)=keys.enumerate().map(((i,k))=>{
  let n=if en {records.filter(u=>u.name==k).map(u=>affname(u,true)).find(ok)}else{k}
  if ok(n){[#if keys.len()>1{super(str(i+1));h(.18em)}#n]}
 }).filter(ok).join(if en{"; "}else{"；"})
 let txt(x,size,font:zh-serif,b:false)=text(font:font,size:size,weight:if b{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,x)
 let line-block(x,above:0pt,below:0pt)=block(width:100%,above:above,below:below,x)
 let title(t,q,font:zh-serif)=align(center,block(sticky:true,above:0pt,below:8pt,txt(t,q,font:font,b:true)))
 let field(k,x)=if ok(x){line-block([#strong(k)#x],above:3pt,below:3pt)}
 let section(x)=block(sticky:true,above:12pt,below:6pt,txt(x,12pt,font:zh-strong,b:true))
 let note=<cbkx-explanatory-note>
 set document(title:meta.title,author:names(false))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
 set heading(numbering:(..ns)=>{
  let a=ns.pos();let p=a.last()
  if a.len()==1 {numbering("一、",p)}
  else if a.len()==2 {numbering("（一）",p)}
  else if a.len()==3 {str(p)+"."}
  else {numbering("（1）",p)}
 })
 show heading:it=>context {
  set par(first-line-indent:0pt)
  block(sticky:true,above:10pt,below:6pt,txt([#if it.numbering!=none {counter(heading).display(it.numbering);h(.5em)}#it.body],12pt,font:zh-strong,b:true))
 }
 set footnote.entry(separator:none,clearance:9pt,gap:2pt)
 show footnote.entry: n=>if n.note.numbering=="*" {
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  block(above:0pt,below:0pt,{line(length:38mm,stroke:.45pt);v(5pt);txt([\*#h(.35em)#n.note.body],9.5pt)})
 }
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 show figure.caption:set align(center)
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  title([#meta.title#if signed and ok(m("funding")){footnote(numbering:"*",[基金项目：#m("funding")])}],19pt,font:zh-strong)
  if names(false).len()>0{align(center,name-row(false))}
  if ok(unit-row(false)){align(center,unit-row(false))}
  if signed and ok(m("correspondence_address")){align(center,m("correspondence_address"))}
  field("摘　要：",s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  field("中图分类号：",m("classification"))
  if ok(m("title_en")){v(7pt);title(m("title_en"),14pt,font:latin-serif)}
  if names(true).len()>0{align(center,txt(name-row(true),11pt,font:latin-serif))}
  if ok(unit-row(true)){align(center,txt(unit-row(true),11pt,font:latin-serif))}
  field("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 v(9pt)
 {
  show footnote:n=>context{
   let i=query(selector(note).before(here(),inclusive:false)).len()+1
   [#metadata(n.body)#note#super(link(label("cbkx-endnote-"+str(i)),numbering("①",i)))]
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
  if signed and ok(s("acknowledgements")){section[致谢];s("acknowledgements")}
  context {
   let n=query(note)
   if n.len()>0{
    section[注释]
    for (i,r) in n.enumerate(){
     [#block(width:100%,above:0pt,below:6pt,breakable:true,[#link(r.location(),numbering("①",i+1))#h(.5em)#r.value])#label("cbkx-endnote-"+str(i+1))]
    }
   }
  }
  if slots.bibliography not in (none,[],[ ]){
   section[参考文献]
   {(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
  }
  if signed{
   if ok(m("biography")){field("作者简介：",m("biography"))}
   else if names(false).len()>0{
    field("作者简介：",authors.map(a=>[#a.name#if aff(a).len()>0{[，#aff(a).map(u=>affname(u,false)).filter(ok).dedup().join("、")]}]).join("；"))
   }
   field("通讯作者电子邮箱：",m("correspondence_email"))
  }
 }
}
