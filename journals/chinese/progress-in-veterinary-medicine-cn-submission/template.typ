#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      p.words
      align(center,p.captions)
    })
    let note=if p.note!=none{
      block(width:100%,above:2pt,align(left,text(size:7.5pt,p.note)))
    }
    if p.above{cap;align(center,p.body);note}else{align(center,p.body);cap;note}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let en-unit(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}#if ids(a).len()>0{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1). #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:56.7pt,top:56pt,bottom:56pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:16pt)
  set text(font:zh-serif,size:9.7pt,lang:"zh",top-edge:9.7pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.02pt,spacing:6.02pt,justify:true)
  let row(c,fs:8pt,face:zh-serif,where:left,gap:3pt,weight:"regular",inset:0pt,pitch:16pt)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,fs:17pt,face:zh-strong,where:center,weight:"regular",gap:9pt,pitch:29pt)
    if authors.len()>0{row(names(),fs:11.2pt,where:center,face:zh-kai,pitch:15.72pt,gap:4pt)}
    if units.len()>0{row([（#addresses()）],fs:8.25pt,where:center,pitch:14pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:9.7pt,inset:0pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9.7pt,inset:0pt)}
    if (("classification","document_code","doi","article_number").any(k=>has(get(k)))){
      row([
        #if has(get("doi")){[#strong[DOI:] #get("doi")　]}
        #if has(get("classification")){[#strong[中图分类号：]#get("classification")　]}
        #if has(get("document_code")){[#strong[文献标识码：]#get("document_code")　]}
        #if has(get("article_number")){[#strong[文章编号：]#get("article_number")]}
      ],fs:9.7pt,inset:0pt)
    }
  }
  let english-end={
    if has(get("title_en")){row(get("title_en"),fs:13pt,face:latin-serif,where:center,weight:"bold",gap:6pt,pitch:17pt)}
    if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),fs:9.7pt,face:latin-serif,where:center,pitch:15.72pt)}
    if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],fs:8.25pt,face:latin-serif,where:center,pitch:13pt)}
    if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],fs:9.7pt,face:latin-serif,inset:0pt,pitch:15.72pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:9.7pt,face:latin-serif,inset:0pt,pitch:15.72pt)}
  }
  let note-list=()
  if authors.len()>0{
    for (key,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding","通信作者")){
      if has(get(key)){note-list.push([#label：#get(key)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){note-list.push([#a.name　E-mail: #a.email])}
    }
  }
  let notes={
    if note-list.len()>0{
      line(length:30%,stroke:.5pt)
      for n in note-list{row(n,fs:8.25pt,pitch:13pt,gap:1pt)}
    }
  }
  // The full-width front matter must remain pageable for a long abstract.
  context{
    let full=481.9pt
    if measure(front,width:full).height+measure(notes,width:full).height > 600pt{
      set page(..frame,columns:1)
      if note-list.len()>0 and measure(notes,width:full).height < 200pt{
        place(bottom,float:true,clearance:8pt,notes)
        front
      }else{
        front
        notes
      }
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if note-list.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:9.7pt,weight:"regular")
  show heading.where(level:1):set text(size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  show heading.where(level:1): h => {
    if h.body in ([引言],[引 言],[引　言]) {
      counter(heading).update(0)
    } else { h }
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.25pt,top-edge:8.25pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6.5pt,below:6.5pt)
  set table(align:left+top)
  show table.cell:set text(size:7.3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.25pt,spacing:3.25pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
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
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt,pitch:15.75pt)}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,sticky:true,above:6pt,below:4pt,align(left,text(font:zh-strong,size:9.7pt)[参考文献]))
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:7.3pt,top-edge:7.3pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:7.3pt,leading:4pt,hanging-indent:2em)}
  }
  if not meta.is_blind and has(get("contact_address")) {
    row([联系人及邮寄地址：#get("contact_address")],fs:8.25pt,pitch:13pt)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a=>oni-a.at("name_en",default:"") not in (none,"")) {
    context {
      if measure(english-end,width:481.9pt).height > 310pt {
        set page(..frame,columns:1)
        english-end
      } else {
        place(bottom,scope:"parent",float:true,clearance:8pt,english-end)
      }
    }
  }
}
