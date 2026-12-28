
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:())
 let units=people.map(aff).flatten().map(u=>u.name).filter(ok).dedup()
 let basis=(latin-serif,zh-serif).flatten()
 let hei=latin-serif.slice(0,2)+zh-sans
 let field(k,v,sticky:false)=if ok(v){block(width:100%,above:4pt,below:4pt,sticky:sticky,[#strong(k)#v])}
 let section(x)=block(sticky:true,above:12pt,below:6pt,strong(x))
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:basis,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
  
  set footnote.entry(separator:line(length:32mm,stroke:.45pt),clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set heading(numbering:(..n)=>{
  let a=n.pos()
  numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1."}else{"（1）"},a.last())
 })
 show heading:it=>context{
  set par(first-line-indent:0pt,justify:false)
  let size=if it.level==1{14pt}else{12pt}
  set text(font:hei,size:size,weight:if it.level<=2{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
  block(sticky:true,above:10pt,below:6pt,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body])
 }
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.75em))
 show figure.caption:set text(font:basis,size:9pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 if named and (people.len()>0 or ("author_biography","postal_address","contact_phone","funding").map(m).any(ok)){
  {
   set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
   align(center,block(sticky:true,below:9pt,text(font:hei,size:19pt,top-edge:19pt,bottom-edge:0pt,weight:"bold",meta.title)))
   section[作者信息]
   if people.len()>0{
    let rows=people.map(a=>{
      let ar=aff(a).map(u=>u.name).filter(u=>u in units).dedup()
      let ids=ar.map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    })
    field("作者姓名：",rows.join("，"))
    if units.len()>0{
     let orgs=units.enumerate().map(((i,u))=>[#if units.len()>1{str(i+1)+". ";h(.25em)}#u])
     field("作者单位：",orgs.join("；"))
    }
    let email=people.filter(a=>ok(a.at("email",default:none))).map(a=>[#a.name：#a.email])
    if email.len()>0{field("电子信箱：",email.join("；"))}
   }
   field("作者职称和职务：",m("author_biography"))
   field("通信地址及邮编：",m("postal_address"))
   field("联系电话：",m("contact_phone"))
   field("基金项目：",m("funding"))
  }
  pagebreak(weak:true)
 }
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  align(center,block(sticky:true,below:9pt,text(font:hei,size:19pt,top-edge:19pt,bottom-edge:0pt,weight:"bold",meta.title)))
  field("摘　要：",s("abstract"),sticky:meta.keywords_list.len()>0)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if ok(m("title_en")){align(center,block(sticky:true,above:8pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
  field("Abstract: ",s("abstract-en"),sticky:meta.keywords_en_list.len()>0)
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 v(8pt)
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
 {
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section[参考文献：];({render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
 }
}
