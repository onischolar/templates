#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附錄 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附錄])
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
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let attachment=m("document_kind")=="author-info"
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let wanted=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  let row(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:8.7pt,spacing:8.7pt,justify:pos==left)
      align(pos,c)
    })
  }
  let star=if signed and not attachment and (has(m("funding")) or has(s("acknowledgements"))){
    footnote({if has(m("funding")){m("funding");parbreak()};s("acknowledgements")},numbering:_=>[\*])
  }
  row([#meta.title#if not has(m("subtitle")){star}],face:zh-strong,size:20pt,weight:"bold",pos:center,above:12pt,below:14pt,sticky:true)
  if has(m("subtitle")){row([——#m("subtitle")#star],face:zh-kai,size:16pt,pos:center,sticky:true)}
  if star!=none{counter(footnote).update(0)}
  if attachment{
    if has(m("title_en")){row(m("title_en"),face:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)}
    row([作者資料],weight:"bold",size:14pt,pos:center,sticky:true)
    for a in authors{
      row(a.name,weight:"bold",sticky:true)
      if has(a.at("name_en",default:"")){row(a.name_en,face:latin-serif)}
      for u in a.at("affiliation_list",default:()){
        if has(u.name){row(u.name)}
        if has(u.at("name_en",default:"")){row(u.name_en,face:latin-serif)}
      }
      if has(a.at("email",default:"")){row(a.email,face:latin-serif)}
    }
    if has(m("author_bio")){row([職稱：#m("author_bio")])}
    if has(m("contact")){row([聯絡資料：#m("contact")])}
    if has(m("funding")){row([資助項目：#m("funding")])}
    if has(s("acknowledgements")){row(s("acknowledgements"))}
  }else{
    if signed and authors.len()>0{row(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:right,below:18pt)}
    if has(s("abstract")){
      row([提　要],size:15pt,pos:center,above:18pt,below:12pt,sticky:true)
      row(s("abstract"),face:zh-kai,indent:2em)
    }
    if meta.keywords_list.len()>0{row([#strong[關鍵詞：]#meta.keywords_list.join("　")],face:zh-kai,above:12pt,below:18pt)}
    set heading(numbering:(..v)=>{
      let n=v.pos()
      let patterns=("一、","（一）","1.","（1）","a)")
      numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
    })
    show heading:set text(font:zh-strong,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
    show quote.where(block:true):q=>block(width:100%,above:18pt,below:18pt,{
      set text(font:zh-kai,size:12pt)
      set par(first-line-indent:0pt)
      pad(left:3em,q.body)
    })
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[圖])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
    set math.equation(numbering:"(1)",supplement:[式])
    s("body")
    if has(s("appendix")){render-appendix(s("appendix"))}
    if has(s("notes")){s("notes")}
    if signed {
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
      if has(m("author_bio")) or units.len()>0{
        let details=units + (if has(m("author_bio")){(m("author_bio"),)}else{()})
        row([（作者：#details.dedup().join("；")）],size:11pt,pos:right)
      }
      if has(m("contact")){row([聯絡資料：#m("contact")],size:10pt)}
    }
    let entries=slots.at("bib_entries",default:()).map(e=>{let copy=e;copy.insert("label",none);copy})
    let manual=s("bib_manual")
    if has(manual) or entries.len()>0{
      pagebreak(weak:true)
      row([引 用 書 目],size:18pt,weight:"bold",pos:center,above:12pt,below:18pt,sticky:true)
      if has(manual){manual}
      if slots.bib_entries.any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:1em,leading:8.7pt,entry-spacing:8.7pt)
      }else{
        let sort(e)={
          let a=wanted.position(k=>k==e.key or k==e.id)
          if a==none{wanted.len()+e.order}else{a}
        }
        let book(e)=e.type in ("book","classic","report","thesis","standard","manuscript")
        let groups=(([中文],entries.filter(e=>e.lang=="zh")),([日文],entries.filter(e=>e.lang=="ja")),([其他外文],entries.filter(e=>e.lang!="zh" and e.lang!="ja"))).filter(g=>g.at(1).len()>0)
        for (label,es) in groups{
          if groups.len()>1{row(label,weight:"bold",sticky:true)}
          let books=es.filter(book)
          let articles=es.filter(e=>not book(e))
          if books.len()>0{
            if articles.len()>0{row([（一）專書],weight:"bold",sticky:true)}
            oni-bib-default(mode:"hanging",entries:books.sorted(key:sort),hanging-indent:1em,leading:8.7pt,entry-spacing:8.7pt)
          }
          if articles.len()>0{
            if books.len()>0{row([（二）論文],weight:"bold",sticky:true)}
            oni-bib-default(mode:"hanging",entries:articles.sorted(key:sort),hanging-indent:1em,leading:8.7pt,entry-spacing:8.7pt)
          }
        }
      }
    }
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      pagebreak(weak:true)
      if has(m("title_en")){row(m("title_en"),face:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)}
      if signed{
        let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
        let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
        if names.len()>0{row(names.join(", "),face:latin-serif,size:13pt,weight:"bold",pos:center,sticky:true)}
        if units.len()>0{row([(#units.join("; "))],face:latin-serif,size:11pt,pos:center,sticky:true)}
      }
      if has(s("abstract-en")){row([Abstract],face:latin-serif,weight:"bold",sticky:true);row(s("abstract-en"),face:latin-serif,indent:2em)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif,above:12pt)}
    }
  }
}
