#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:26mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  let circle(n)={
    if n<=20{str.from-unicode(0x245f+n)}
    else if n<=35{str.from-unicode(0x3251 + n - 21)}
    else if n<=50{str.from-unicode(0x32b1 + n - 36)}
    else{numbering("(1)",n)}
  }
  set footnote(numbering:circle)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,size:22pt,font:zh-serif,bold:true,a:center,above:8pt,below:12pt,sticky:true)
  if has(p("subtitle")){
    row([——#p("subtitle")],size:15pt,font:zh-serif,a:center,sticky:true)
  }
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[内容提要]#h(1em)#s("abstract")],size:11pt,font:zh-kai)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")],size:11pt,font:zh-kai,below:10pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{n.map(str).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:zh-fangsong,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let bib-lang=meta.at("lang",default:"zh-CN")
    let review-note=if bib-lang in ("zh-TW","zh-HK","zh-Hant"){[手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。]}
      else if bib-lang.starts-with("zh"){[手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。]}
      else{[Manually entered references are shown only in the complete checking copy, not in the note-style submission.]}
    block(width:100%,above:6pt,below:6pt,review-note)
    if meta.at("output_part",default:"complete")=="complete"{slots.at("bib_manual",default:none)}
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),size:15pt,font:latin-serif,bold:true,a:center,above:14pt)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  // The submission rule calls for a separate author sheet and a manuscript without personal data.
  if not meta.is_blind and (authors.len()>0 or (p("author_bio"),p("contact"),p("funding"),s("acknowledgements")).any(has)){
    if has(s("body")){pagebreak(weak:true)}
    row([作者信息],font:zh-strong,size:15pt,bold:true,a:center)
    if authors.len()>0{
      for author in authors{
        row(author.name,font:zh-strong,bold:true)
        let units=author.affiliation_list.map(u=>u.name).filter(has).dedup()
        if units.len()>0{row([工作单位：#units.join("；")])}
        let email=author.at("email",default:"")
        if has(email){row([电子邮箱：#email])}
      }
    }
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("contact")){row([联系方式：#p("contact")])}
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  }
}
