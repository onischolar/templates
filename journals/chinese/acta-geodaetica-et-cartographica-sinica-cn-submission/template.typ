#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let aa = if named { meta.authors } else { () }
  let g(k) = meta.at(k, default: none)
  let s(k) = slots.at(k, default: none)
  let has(c) = c not in (none, "", [], [ ])
  let raw = aa.map(a => a.affiliation_list).flatten()
  let units = raw.map(u => u.name).filter(has).dedup()
  let trans(name) = {
    let u = raw.find(a => a.name == name and has(a.at("name_en", default: none)))
    if u != none { u.name_en }
  }
  let authors(en: false) = {
    let names = if en { aa.filter(a => has(a.at("name_en", default: none))) } else { aa }
    names.map(a => {
      let n = if en { a.name_en } else { a.name }
      let ids = a.affiliation_list.map(u => u.name).dedup().filter(u => u in units)
      [#n#if ids.len()>0 { super(ids.map(u=>str(units.position(x=>x==u)+1)).join(",")) }]
    }).join(if en { ", " } else { "，" })
  }
  let aff(en: false) = {
    units.enumerate().filter(((i,u)) => not en or has(trans(u))).map(((i,u)) =>
      [#(i+1). #if en { trans(u) } else { u }]).join(linebreak())
  }
  let plain(c, size: 10pt, font: zh-serif, weight: "regular", pitch: 15.7pt,
    above: 0pt, below: 0pt, sticky: false) = block(width: 100%,
      above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(0pt,pitch - size),
        spacing: calc.max(0pt,pitch - size), justify: true)
      c
    })
  let field(k, title, en:false) = if has(g(k)) {
    plain([#strong[#title]#g(k)], size: 8.5pt,
      font: if en { latin-serif } else { zh-serif }, pitch: 13.2pt)
  }
  let title = if meta.title.clusters().len()>30 { meta.title.clusters().slice(0,29).join()+"…" } else { meta.title }
  set document(title: meta.title, author: aa.map(a=>a.name))
  set page(paper: "a4", margin: (x: 57pt, top: 80pt, bottom: 55pt),
    columns: 2, header-ascent: 35%, header: context {
      let n = counter(page).get().first()
      if n>1 {
        set text(font: zh-serif, size: 8pt)
        set par(first-line-indent: 0pt)
        grid(columns:(1fr, 6fr, 1fr), align:(left,center,right),
          if calc.even(n){str(n)}else{if has(g("issue")){[第#g("issue")期]}else{[]}},
          if calc.even(n){[测绘学报　Acta Geodaetica et Cartographica Sinica]}else{title},
          if calc.odd(n){str(n)}else{[]})
        line(length:100%,stroke:.35pt)
      }
    })
  set columns(gutter: 14pt)
  set text(font: zh-serif, size: 10pt, top-edge: 10pt, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent:(amount:2em,all:true), leading:5.7pt, spacing:5.7pt, justify:true)
  let front = {
    set par(first-line-indent:0pt)
    grid(columns:(1fr,1fr),align:(left,right),
      text(font:zh-strong,size:10pt,[测绘学报]),
      text(size:8pt,if has(g("year")) and has(g("volume")) and has(g("issue")){
        [#g("year")年 第#g("volume")卷 第#g("issue")期：1001—1595]
      }else{[1001—1595]}))
    line(length:100%,stroke:.6pt)
    grid(columns:(1fr,auto),align:(left,right),
      text(font:latin-serif,size:8pt,[Acta Geodaetica et Cartographica Sinica]),
      text(font:latin-serif,size:8pt,[xb.chinasmp.com]))
    plain(meta.title,font:zh-strong,size:15pt,pitch:20pt,above:20pt,below:14pt,sticky:true)
    if aa.len()>0 {plain(authors(),font:zh-kai,size:11.5pt,pitch:16pt,below:6pt)}
    if units.len()>0 {plain(aff(),size:10pt,pitch:15.7pt,below:8pt)}
    let infos=(if has(g("received")){[收稿日期：#g("received")]}else{[]},
      if has(g("revised")){[修回日期：#g("revised")]}else{[]},
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标识码：#g("document_code")]}else{[]}).filter(has)
    if infos.len()>0 {plain(infos.join([　]),size:8.5pt,pitch:13.2pt)}
    field("article_number","文章编号：")
    field("doi","DOI：")
    if named {
      field("funding","基金项目：")
      field("first_bio","第一作者简介：")
      field("correspondence","通信作者：")
    }
    if has(s("abstract")) or meta.keywords_list.len()>0 {
      v(6pt); line(length:100%,stroke:.45pt)
      if has(s("abstract")) {
        plain([#text(font:zh-strong)[摘　要：]#s("abstract")],
          font:zh-kai,size:10pt,pitch:15.7pt,above:7pt)
      }
      if meta.keywords_list.len()>0 {
        plain([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],
          font:zh-kai,size:10pt,pitch:15.7pt,above:7pt)
      }
      line(length:100%,stroke:.45pt)
    }
  }
  place(top,scope:"parent",float:true,clearance:20pt,front)
  if named and (has(g("citation_cn")) or has(g("citation_en"))) {
    place(bottom,scope:"parent",float:true,clearance:10pt,
      block(width:100%,stroke:.5pt,inset:4pt,{
        if has(g("citation_cn")){plain([引文格式：#g("citation_cn")],size:7.5pt,pitch:11pt)}
        if has(g("citation_en")){plain(g("citation_en"),font:latin-serif,size:7.5pt,pitch:11pt)}
      }))
  }
  set footnote.entry(clearance:13pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  // Both localized captions are kept together; subtitles use the figure's own counter.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:8pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  let translated(f, tail, prefix) = {
    let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
    show block:b=>if b.body.func()!=align {
      align(center,text(font:latin-serif,size:8pt,[#prefix #no #b.body]))
    }
    tail
  }
  let notes(tail) = {
    show block:b=>if b.body.func()==align {b}
    tail
  }
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or parts.len() < 2 {f} else {
      let tail=parts.slice(1).join()
      let content={
        block(width:100%,sticky:true,above:6pt,below:5pt,align(center,parts.first()))
        f.caption
        translated(f,tail,[Fig.])
        notes(tail)
      }
      if f.scope=="parent" and f.placement!=none {
        place(f.placement,scope:"parent",float:true,clearance:8pt,content)
      }else{content}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table {f} else{
      let tail=parts.slice(1).join()
      let content={
        block(width:100%,sticky:true,above:7pt,below:4pt,{
          f.caption
          translated(f,tail,[Tab.])
        })
        align(center,t)
        notes(tail)
      }
      if f.scope=="parent" and f.placement!=none {
        place(f.placement,scope:"parent",float:true,clearance:8pt,content)
      }else{
        show block:set block(breakable:true)
        content
      }
    }
  }
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  place.flush()
  let refs=if has(s("bibliography")){
    plain([参考文献：],font:zh-strong,size:10pt,sticky:true,below:3pt)
    if has(g("translated_refs")) and slots.bib_entries.len()>0{
      let translations=(:)
      for ln in g("translated_refs").split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{
          translations.insert(parts.first(),parts.slice(1).join("="))
        }
      }
      let entries=slots.bib_entries.map(e=>{
        let translated=translations.at(e.key,default:none)
        if has(translated){
          e.body=[#e.body#linebreak()#text(font:latin-serif,translated)]
        }
        e
      })
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:8pt,leading:5pt)}
      render-bib(oni-bib-default(entries:entries),size:8pt,leading:5pt)
    }else{render-bib(s("bibliography"),size:8pt,leading:5pt)}
  }else{[]}
  if has(refs){
    set page(columns:1)
    refs
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if has(g("title_en")){plain(g("title_en"),font:latin-serif,size:15pt,pitch:20pt,weight:"bold",above:18pt,below:12pt,sticky:true)}
    if aa.any(a=>has(a.at("name_en",default:none))){plain(authors(en:true),font:latin-serif,size:10pt,pitch:15pt,below:6pt)}
    if units.any(u=>has(trans(u))){plain(aff(en:true),font:latin-serif,size:8pt,pitch:13pt,below:6pt)}
    if has(s("abstract-en")){plain([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:8.5pt,pitch:13.2pt)}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:8.5pt,pitch:13.2pt,above:8pt)}
    if named{
      field("funding_en","Foundation support: ",en:true)
      field("first_bio_en","First author: ",en:true)
      field("correspondence_en","Corresponding author: ",en:true)
    }
  }
}
