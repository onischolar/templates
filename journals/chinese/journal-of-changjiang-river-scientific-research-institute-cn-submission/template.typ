#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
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
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let setting(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=affiliations.map(x=>x.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geometry=(paper:"a4",margin:(x:19mm,y:25.4mm),numbering:"1",number-align:bottom+right)
  set page(..geometry,columns:2)
  set columns(gutter:7.48mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let byline(a,english:false)={
    let n=a.at("name_en",default:"")
    if english and present(n){n}else{a.name}
    let belonging=a.at("affiliation_list",default:()).map(v=>v.name).filter(n=>n in unit-names).dedup()
    if belonging.len()>0{super(belonging.map(n=>str(unit-names.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let unitline(english:false)={
    let rows=()
    for (i,n) in unit-names.enumerate(){
      let match=affiliations.find(x=>x.name==n and present(x.at("name_en",default:"")))
      let val=if english{if match!=none{match.name_en}else{none}}else{n}
      if present(val){rows.push([#(i+1). #val])}
    }
    rows.join(if english{"; "}else{"；"})
  }
  let centertext(body,face:zh-serif,size:10.5pt,weight:"regular",after:5.1pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
    align(center,body)
  })
  let named-block(name,body,english:false)=block(width:100%,above:0pt,below:5.1pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",name)
    body
  })
  let firstnotes=()
  if not meta.is_blind{
    let dates=()
    for (k,n) in (("received_date","收稿日期："),("revised_date","修回日期："),("accepted_date","接受日期：")){
      if present(setting(k)){dates.push([#n#setting(k)])}
    }
    if dates.len()>0{firstnotes.push(dates.join("；"))}
    for (k,n) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系地址：")){
      if present(setting(k)){firstnotes.push([#n#setting(k)])}
    }
  }
  let note-present=firstnotes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if note-present{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let frontmatter()={
    centertext(meta.title,face:zh-strong,size:16pt,weight:"bold",after:8pt)
    if authors.len()>0{
      centertext(authors.map(a=>byline(a)).join("，"),size:12pt)
      if unit-names.len()>0{centertext([( #unitline() )],sticky:false)}
    }
    if present(content("abstract")){named-block("摘　要：",content("abstract"))}
    if meta.keywords_list.len()>0{named-block("关键词：",meta.keywords_list.join("；"))}
    let items=()
    for (k,n) in (("clc","中图分类号："),("document_code","文献标志码：")){
      if present(setting(k)){items.push([#n#setting(k)])}
    }
    if items.len()>0{named-block("",items.join(h(2em)))}
    if present(setting("article_number")){named-block("文章编号：",setting("article_number"))}
    if present(setting("doi")){named-block("DOI: ",setting("doi"),english:true)}
    if present(setting("title_en")){
      centertext(setting("title_en"),face:latin-serif,size:16pt,weight:"bold",after:8pt)
      if authors.len()>0{
        centertext(authors.map(a=>byline(a,english:true)).join(", "),face:latin-serif)
        let e=unitline(english:true)
        if present(e){centertext([( #e )],face:latin-serif,sticky:false)}
      }
    }
    if present(content("abstract-en")){named-block("Abstract: ",content("abstract-en"),english:true)}
    if meta.keywords_en_list.len()>0{named-block("Key words: ",meta.keywords_en_list.join("; "),english:true)}
  }
  let manuscript=content("body")
  let first-heading=if present(manuscript){manuscript.at("children",default:(manuscript,)).find(v=>v.func()==heading and v.at("depth",default:1)==1)}else{none}
  let offset=if first-heading!=none and first-heading.body in ([引言],[前言],[绪论]){1}else{0}
  let chapter-number(..ns)={
    let a=ns.pos()
    if a.len()>0{(a.first() - offset,..a.slice(1)).map(str).join(".")}
  }
  set heading(numbering:chapter-number)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(above:8.5pt,below:8.5pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.1pt,below:5.1pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  context {
    let fheight=measure(block(width:100%,frontmatter()),width:172mm).height
    let nheight=if note-present{measure(text(size:9pt,firstnotes.join(linebreak())),width:82.26mm).height}else{0pt}
    if fheight+nheight+32pt>246mm{
      set page(..geometry,columns:1)
      if note-present{footnote(numbering:_=>[],firstnotes.join(linebreak()))}
      frontmatter()
      set page(..geometry,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,frontmatter()))
      if note-present{footnote(numbering:_=>[],firstnotes.join(linebreak()))}
    }
    if present(manuscript){manuscript}
    if present(content("appendix")){render-appendix(content("appendix"))}
    if not meta.is_blind and present(content("acknowledgements")){heading(numbering:none)[致谢];content("acknowledgements")}
    if present(content("bibliography")){
      block(width:100%,above:6pt,below:5.1pt,sticky:true,text(font:zh-strong,size:12pt,weight:"bold")[参考文献：])
      set par(justify:false)
      render-bib(content("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }
    if present(content("abstract-long-zh")){
      set page(..geometry,columns:1)
      heading(numbering:none)[中文结构式长摘要]
      content("abstract-long-zh")
    }
  }
}
