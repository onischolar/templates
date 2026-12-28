#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=11.16pt
  let pitch=19.2pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:200mm,height:280mm,margin:(x:18.5mm,top:25.5mm,bottom:16mm),
    numbering:"1",header:context align(if calc.odd(here().page()){right}else{left},
      text(font:latin-serif,size:9.7pt,[·#h(.2em)#counter(page).display()#h(.2em)·])),footer:none)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    if p.len()==1{[#numbering("一",p.last())、]}
    else if p.len()==2{[（#numbering("一",p.last())）]}
    else{[]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let fs=if hd.level==1{13pt}else{size}
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if hd.level==1{center}else{left},pad(left:if hd.level==1{0pt}else{2em},
        text(font:zh-serif,size:fs,top-edge:fs,bottom-edge:0pt,[#n#hd.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9.7pt,top-edge:9.7pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  full(meta.title,fs:22.5pt,where:center,gap:14pt,sticky:true)
  if g("subtitle")!=""{full([——#g("subtitle")],fs:16pt,where:center,gap:10pt,sticky:true)}
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!=""{
    block(width:100%,above:pitch,below:pitch,{
      line(length:100%,stroke:.4pt)
      v(4pt,weak:true)
      pad(x:24pt,{
        set text(font:zh-fangsong,size:size,top-edge:size,bottom-edge:0pt)
        set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
        if has("abstract"){[#text(font:zh-sans)[内容摘要：]#s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("　")];parbreak()}
        if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")]}
      })
      v(4pt,weak:true)
      line(length:100%,stroke:.4pt)
    })
  }
  show quote.where(block:true):set text(font:zh-fangsong,size:size)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(font:zh-serif,size:9.7pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){{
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
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:13pt,weight:"bold",where:center,gap:pitch,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("author_bio")!="" or g("contact")!="" or has("acknowledgements")){
    pagebreak(weak:true)
    full([作者信息],font:zh-sans,fs:16pt,where:center,gap:pitch)
    if authors.len()>0{
      full([论文题名：#meta.title#if g("subtitle")!=""{[——#g("subtitle")]}])
      for a in authors{
        full([作者姓名：#a.name])
        let units=a.affiliation_list.map(u=>u.name).filter(u=>u not in ("",none)).dedup()
        if units.len()>0{full([作者单位：#units.join("；")])}
        if a.at("email",default:"") not in ("",none){full([电子邮箱：#a.email])}
      }
    }
    if g("author_bio")!=""{full([作者简介：#g("author_bio")])}
    if g("contact")!=""{full([联系方式：#g("contact")])}
    if g("funding")!=""{full([基金项目：#g("funding")])}
    if has("acknowledgements"){full([致谢：#s("acknowledgements")])}
  }
}
