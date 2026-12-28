#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=if val("body_size")=="9"{9pt}else{10.5pt}
  let endnotes=val("note_location")!="page"
  let lead=size*.2
  let target(n)=label("jxss-note-"+str(n))
  let geo=(paper:"a4",margin:(x:25mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..geo,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(body,face:zh-serif,fs:9pt,weight:"regular",where:left,gap:3pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.2,spacing:fs*.2,justify:where==left)
    align(where,body)
  })
  let front()={
    if present(val("word_count")){row([全文字数：#val("word_count")],where:right)}
    row(meta.title,face:zh-strong,fs:24pt,weight:"bold",where:center,gap:10pt,sticky:true)
    if present(val("subtitle")){row([——#val("subtitle")],face:zh-kai,fs:14pt,where:center,gap:10pt,sticky:true)}
    if authors.len()>0{row(authors.map(a=>a.name).join("　"),face:zh-strong,fs:12pt,where:right,gap:10pt)}
    let front-fields=present(sect("abstract")) or meta.keywords_list.len()>0 or authors.len()>0
    if front-fields{
      line(length:100%,stroke:.5pt)
      v(4pt)
      if present(sect("abstract")){row(sect("abstract"),face:zh-kai)}
      if meta.keywords_list.len()>0{row([［关键词］#meta.keywords_list.join("；")],face:zh-kai)}
      if not meta.is_blind{
        let info=()
        for a in authors{
          let us=a.at("affiliation_list",default:()).map(u=>u.name).filter(present).dedup()
          if us.len()>0{info.push([#a.name，#us.join("；")])}
        }
        if info.len()>0{row(info.join("；"),face:zh-kai)}
        if present(val("author_bio")){row(val("author_bio"),face:zh-kai)}
        if present(val("funding")){row([基金项目：#val("funding")],face:zh-kai)}
        if present(val("corresponding_info")){row([通信作者：#val("corresponding_info")],face:zh-kai)}
        if present(val("contact_address")){row([联系方式：#val("contact_address")],face:zh-kai)}
      }
      line(length:100%,stroke:.5pt)
      v(5pt)
    }
  }
  // The journal distinguishes explanatory notes from numbered references.
  set footnote(numbering:"①")
  set footnote.entry(separator:if endnotes{[]}else{line(length:35%,stroke:.5pt)},clearance:if endnotes{0pt}else{8pt},gap:if endnotes{0pt}else{3pt})
  show footnote.entry: e=>if endnotes{none}else{e}
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show footnote: f=>if endnotes{
    context{
      let n=counter(footnote).at(f.location()).first()
      super(link(target(n),numbering("①",n)))
    }
  }else{f}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[(#numbering("一",n.last()))]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("(1)",n.last())}
    else{numbering("a.",n.last())}
  })
  show heading:set text(font:zh-strong,size:size,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai)
  show heading.where(level:3):set text(font:zh-serif)
  show heading.where(level:4):set text(font:zh-serif)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show quote.where(block:true):set text(font:zh-fangsong)
  show quote.where(block:true):set block(inset:(left:2em,right:0pt),above:lead,below:lead)
  set figure(numbering:"1")
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.words
      block(width:100%,sticky:true,below:4pt,align(center,p.captions))
    }
    p.body
    if not p.above{block(width:100%,above:4pt,align(center,p.captions))}
    if p.note!=none{block(width:100%,above:3pt,align(left,p.note))}
    // Explanatory markers are already collected into one numbered endnote list.
    if not endnotes{p.footnotes}
  })
  set math.equation(numbering:"(1)",number-align:end)
  let body=sect("body")
  context{
    if not present(body){
      set page(..geo,columns:1)
      front()
    }else{
      let front-h=measure(block(width:100%,front()),width:160mm).height
      if front-h+40pt>246mm{
        set page(..geo,columns:1)
        front()
        set page(..geo,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
      }
      body
    }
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
    if present(sect("appendix")){ render-appendix(sect("appendix")) }
    if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
    if endnotes{
      context{
        let items=query(footnote)
        if items.len()>0{
          row([注释：],face:zh-kai,weight:"bold",sticky:true)
          for f in items{
            let n=counter(footnote).at(f.location()).first()
            block(width:100%,{
              set text(font:zh-kai,size:9pt)
              set par(first-line-indent:2em,leading:1.8pt,spacing:1.8pt,justify:false)
              [#numbering("①",n)#target(n) #f.body]
            })
          }
        }
      }
    }
    if present(sect("bibliography")){
      row([［参考文献］],face:zh-kai,weight:"bold",where:center,sticky:true)
      set par(justify:false)
      set text(font:zh-kai)
      render-bib(sect("bibliography"),size:9pt,leading:1.8pt,entry-spacing:1.8pt)
    }
    if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(a=>present(a.at("name_en",default:""))){
      set page(..geo,columns:1)
      if present(val("title_en")){
        row(val("title_en"),face:latin-serif,fs:14pt,weight:"bold",where:center,sticky:true)
      }
      if authors.any(a=>present(a.at("name_en",default:""))){row(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),face:latin-serif,fs:11pt,where:center)}
      if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt)}
    }
  }
}
