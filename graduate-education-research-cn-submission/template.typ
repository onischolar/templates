
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let has(v)=v!=none and v!=""
  let units-raw=authors.map(a=>a.affiliation_list).flatten()
  let units=units-raw.map(u=>u.name).filter(has).dedup()
  let tr(u)=units-raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let usym(u)=numbering("a",units.position(x=>x==u)+1)
  let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
  let flow(body,font:zh-serif,sz:10.5pt,advance:22pt,indent:0pt,just:false,locale:"zh")={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:locale)
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let hanglines(k,v,sticky:false)=if has(v) {
    block(sticky:sticky,above:7.5pt,[#h(2em)#strong(k)#v])
  }
  let foot-lines=()
  if named and has(val("author_bios")) {
    foot-lines.push([作者简介：#val("author_bios").split("\n").filter(has).join(linebreak())])
  }
  if named and has(val("funding")) {foot-lines.push([基金项目：#val("funding")])}
  let foot=foot-lines.join(linebreak())
  let fields(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>has(a.at(k,default:none)))
    let uu=units.filter(u=>not en or tr(u)!=none)
    let font=if en {latin-serif}else{kai}
    let lang=if en {"en"}else{"zh"}
    if aa.len()>0 {
      align(center,block(sticky:uu.len()>0,above:7.5pt,flow({
        aa.map(a=>{
          let asyms=a.affiliation_list.map(r=>r.name).dedup().filter(u=>u in uu).map(usym)
          [#a.at(k)#if units.len()>1 and asyms.len()>0 {super(asyms.join(","))}]
        }).join(if en {", "}else{"，"})
        if not en and foot-lines.len()>0 {super(footnote(numbering:"1",foot))}
      },font:font,advance:18pt,locale:lang)))
    }
    if uu.len()>0 {
      let text-units=uu.map(u=>[#if units.len()>1 {[#usym(u). ]}#if en {tr(u).name_en}else{u}]).join(if en {"; "}else{"；"})
      align(center,block(sticky:true,above:if en {8pt}else{9.5pt},below:if en {0pt}else{16.5pt},flow(
        if en {[(#text-units)]}else{[（#text-units）]},
        font:font,sz:if en {9pt}else{10.5pt},advance:if en {18pt}else{20pt},locale:lang)))
    }
  }
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer-descent:11.2pt,footer:context {
    set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt)
    h(135.8pt)
    counter(page).display("1")
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set footnote.entry(separator:line(length:35%,stroke:.55pt),clearance:6pt,gap:5pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:11.5pt,below:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:.45pt,inset:(x:4pt,y:3pt))
  v(13.8pt)
  align(center,block(sticky:true,below:16.5pt,text(weight:"bold",flow([
    #meta.title#if not (authors.len()>0) and foot-lines.len()>0 {super(footnote(numbering:"1",foot))}
  ],font:zh-sans,sz:16pt,advance:18pt))))
  if has(val("subtitle")) {
    align(center,block(sticky:true,below:7pt,text(font:zh-sans,size:13pt,weight:"bold",[——#val("subtitle")])))
  }
  fields()
  flow({
    if "abstract" in slots {
      block(sticky:meta.keywords_list.len()>0,above:7.5pt,[
        #h(2em)#text(font:zh-serif,weight:"bold")[摘  要：]#slots.abstract
      ])
    }
    if meta.keywords_list.len()>0 {hanglines("关键词：",meta.keywords_list.join("；"))}
  },font:kai,advance:18pt,just:true)
  if has(val("clc")) or has(val("document_code")) {
    flow(block(above:7.5pt,[
      #h(2em)#if has(val("clc")) {[中图分类号：#val("clc")]}#if has(val("clc")) and has(val("document_code")) {h(2em)}#if has(val("document_code")) {[文献标识码：#val("document_code")]}
    ]),advance:18pt,indent:2em)
  }
  if has(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    if has(val("title_en")) {
      align(center,block(sticky:true,above:22pt,text(font:latin-serif,size:12pt,weight:"bold",val("title_en"))))
    }
    fields(en:true)
    flow({
      hanglines("Abstract: ",slots.at("abstract-en",default:none),sticky:meta.keywords_en_list.len()>0)
      if meta.keywords_en_list.len()>0 {hanglines("Key words: ",meta.keywords_en_list.join("; "))}
    },font:latin-serif,advance:18pt,just:true,locale:"en")
    v(18pt)
  }
  flow(slots.body,indent:2em,just:true)
  if slots.bibliography not in (none,[],[ ]) {
    flow({
      block(sticky:true,above:22pt,below:11.5pt,strong[参考文献：])
      {slots.at("bib_manual", default: none)}
      for e in slots.bib_entries {
        block(below:11.5pt,[
          #if e.target!=none {[#metadata(none)#label(e.target)]}#if e.label!=none {e.label;h(.25em)}#e.body
        ])
      }
    })
  }
  if "appendix" in slots {
    block(sticky:true,above:15pt,below:8pt,strong[附录])
    flow(slots.appendix,indent:2em,just:true)
  }
}
