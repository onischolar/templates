#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "gb-t-7714-2015-note")
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let some(v)=v!=none and v!=""
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(some).dedup()
  let flow(body,sz:10.5pt,advance:16pt,font:zh-serif,indent:0pt,just:false,locale:"zh")={
    set text(font:font,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let fld(k,v,sticky:false)=if some(v) {block(sticky:sticky,above:4pt,[#strong(k)#v])}
  let sec(title)=block(sticky:true,above:10pt,below:6pt,text(font:zh-serif,weight:"bold",title))
  let note-kind=<nmoc-tail-note>
  let note-tag(i)=label("nmoc-note-"+str(i))
  let circle(i)=numbering("①",i)
  let no-targets=slots.bib_entries.map(e=>e.target).filter(some).map(label)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    numbering(if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else{"（1）"},n.last())
  })
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  set table(stroke:.5pt+black,inset:(x:4pt,y:3pt))
  show table:set text(size:9pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt)
  align(center,block(sticky:true,below:7pt,text(font:zh-serif,size:16pt,weight:"bold",meta.title)))
  if some(val("subtitle")) {align(center,block(sticky:true,below:6pt,text(size:13pt,[——#val("subtitle")])) )}
  if some(val("title_en")) {align(center,block(sticky:true,below:7pt,text(font:latin-serif,size:13pt,val("title_en"))))}
  if authors.len()>0 {
    align(center,block(sticky:true,below:5pt,authors.map(a=>{
      let ids=a.affiliation_list.map(x=>x.name).dedup().filter(x=>x in units).map(x=>str(units.position(u=>u==x)+1))
      [#a.name#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
    }).join("，")))
  }
  if units.len()>0 {align(center,block(sticky:true,below:6pt,units.map(u=>[
    #if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#u
  ]).join("；")))}
  flow({
    fld("内容提要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {fld("关键词：",meta.keywords_list.join("；"))}
  })
  flow({
    fld("Abstract: ",slots.at("abstract-en",default:none),sticky:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {fld("Keywords: ",meta.keywords_en_list.join("; "))}
  },font:latin-serif,locale:"en")
  {
    show footnote:n=>context {
      let i=query(selector(note-kind).before(here(),inclusive:false)).len()+1
      [#metadata(n.body)#note-kind#super(link(note-tag(i),circle(i)))]
    }
    flow(slots.body,indent:2em,just:true)
    if "appendix" in slots {sec([附录]);flow(slots.appendix,indent:2em,just:true)}
  }
  context {
    let entries=query(note-kind)
    if entries.len()>0 {
      sec([注释])
      for (i,n) in entries.enumerate() {
        flow(block(above:4pt,below:4pt,{
          show footnote:inner=>inner.body
          show link:l=>if not other-style and (l.dest in no-targets) {l.body}else{l}
          [#metadata(none)#note-tag(i+1)#link(n.location(),circle(i+1))#h(.45em)#n.value]
        }),sz:9pt,advance:14pt)
      }
    }
  }
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if named {
    let fields=(("通讯地址：","postal_address"),("邮政编码：","postal_code"),("联系电话：","contact_phone"),("电子信箱：","contact_email"))
    for (k,n) in fields {fld(k,val(n))}
    if "declaration" in slots or some(val("originality_statement")) {
      sec([独创性声明])
      flow(slots.at("declaration",default:val("originality_statement")),indent:2em,just:true)
    }
  }
}
