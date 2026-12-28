#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let end-english=get("english_position")=="end"
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let short-title=if has(get("running_title")){get("running_title")}else if meta.title.len()<=36{meta.title}else{"太平洋学报"}
  let running-head=context{
    let n=counter(page).get().first()
    block(width:100%,{
      set text(font:zh-serif,size:8.8pt)
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
      if n==1{
        align(center,[太　平　洋　学　报#linebreak()#text(font:latin-serif)[PACIFIC JOURNAL]])
      }else{
        grid(columns:(1fr,1fr),align:(left,right),if calc.odd(n){short-title}else{str(n)},if calc.odd(n){str(n)}else{"太平洋学报"})
      }
      v(2pt)
      line(length:100%,stroke:.5pt)
    })
  }
  let geometry=(paper:"a4",margin:(x:22.5mm,top:29mm,bottom:31mm),header:running-head,numbering:none,footer:context {if counter(page).get().first()==1{align(center,[1])}})
  set page(..geometry,columns:2)
  set columns(gutter:10pt)
  set text(font:zh-serif,size:10.8pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt,justify:true)
  let signature(a,en:false)={
    let translation=a.at("name_en",default:"")
    if en and has(translation){
      let names=translation.split(" ").filter(x=>x!="")
      if a.name.match(regex("[一-龥]"))!=none and names.len()>0{(upper(names.first()),..names.slice(1)).join(" ")}else{translation}
    }else{a.name}
    let membership=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if membership.len()>0{super(membership.map(n=>str(units.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let addresses(en:false)={
    let rows=()
    for (i,n) in units.enumerate(){
      let tr=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let value=if en{if tr!=none{tr.name_en}else{none}}else{n}
      if has(value){rows.push([#(i+1). #value])}
    }
    rows.join(linebreak())
  }
  let center-line(body,font:zh-serif,size:10.8pt,weight:"regular",gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:false)
    align(center,body)
  })
  let abstract-line(label,content,en:false)=block(width:100%,above:0pt,below:5pt,pad(x:if en{0pt}else{22pt},{
    set text(font:if en{latin-serif}else{zh-fangsong},size:if en{10.8pt}else{10.3pt})
    set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    content
  }))
  let english()={
    if has(get("title_en")){
      center-line(get("title_en"),font:latin-serif,size:15pt,weight:"bold",gap:8pt)
      if authors.len()>0{
        center-line(authors.map(a=>signature(a,en:true)).join("　"),font:latin-serif,size:10.5pt,gap:5pt)
        let en-address=addresses(en:true)
        if has(en-address){center-line([(#en-address)],font:latin-serif,size:9pt,gap:9pt,sticky:has(part("abstract-en")))}
      }
    }
    if has(part("abstract-en")){abstract-line("Summary: ",part("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0{abstract-line("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  }
  let notes=()
  let dates=()
  for (k,label) in (("received_date","收稿日期："),("revised_date","修订日期：")){
    if has(get(k)){dates.push([#label#get(k)])}
  }
  if dates.len()>0{notes.push(dates.join("；"))}
  if not meta.is_blind{
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("contact_address","联系地址："),("corresponding_info","通信作者：")){
      if has(get(k)){notes.push([#label#get(k)])}
    }
  }
  let has-note=notes.len()>0
  // The first metadata note has no circle; reference notes follow their
  // actual anchoring page, restarting at one.
  set footnote.entry(separator:line(length:45%,stroke:.5pt),indent:0pt,clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let front()={
    if has(get("doi")){block(width:100%,above:0pt,below:6pt,text(font:latin-serif,size:8pt,[DOI: #get("doi")]))}
    center-line(meta.title,font:zh-kai,size:26pt,weight:"bold",gap:18pt)
    if authors.len()>0{
      center-line(authors.map(a=>signature(a)).join("　"),font:zh-fangsong,size:14pt,gap:15pt)
      if units.len()>0{center-line([（#addresses()）],size:9pt,gap:17pt,sticky:false)}
    }
    if has(part("abstract")){abstract-line("摘要：",part("abstract"))}
    if meta.keywords_list.len()>0{abstract-line("关键词：",meta.keywords_list.join("；"))}
    let marks=()
    for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_code","文章编号：")){
      if has(get(k)){marks.push([#strong[#label]#get(k)])}
    }
    if marks.len()>0{block(width:100%,above:0pt,below:7pt,pad(x:22pt,text(size:9pt,marks.join(h(1em)))))}
    if not end-english{english()}
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else{numbering("1.1.1",..n)}
  })
  show heading:set text(font:zh-strong,size:10.8pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6.4pt,below:6.4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.75em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):set block(above:6.4pt,below:6.4pt)
  context{
    let h=measure(block(width:100%,front()),width:165mm).height
    let note-height=if has-note{measure(text(size:8pt,notes.join(linebreak())),width:80mm).height}else{0pt}
    if h+note-height+32pt>170mm{
      set page(..geometry,columns:1)
      if has-note{footnote(numbering:_=>[],notes.join(linebreak()))}
      front()
      set page(..geometry,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if has-note{footnote(numbering:_=>[],notes.join(linebreak()))}
    }
    part("body")
    if has(part("appendix")){render-appendix(part("appendix"))}
    if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    if has(part("bib_manual")){heading(numbering:none)[参考文献];part("bib_manual")}
    if end-english and (has(get("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0){
      set page(..geometry,columns:1)
      english()
    }
  }
}
