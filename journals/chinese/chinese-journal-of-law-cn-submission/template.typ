#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=11.74pt
  let pitch=18.2pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(inside:31mm,outside:25mm,top:27mm,bottom:24mm),
    binding:left,numbering:"1",footer:context align(if calc.odd(here().page()){right}else{left},
      text(size:9pt,"· " + str(counter(page).get().first()) + " ·")))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let special=h.level==1 and h.body in ([引言],[引 言],[引　言],[结语],[结 语],[结　语])
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:zh-serif,size:if h.level==1{14.75pt}else{size},[#n#h.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8.73pt,top-edge:8.73pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let double-rule()={
    line(length:100%,stroke:.35pt)
    v(1.2pt)
    line(length:100%,stroke:.35pt)
  }
  block(width:100%,above:8pt,below:pitch,pad(left:1em,
    full(meta.title,size:22.55pt,gap:10pt)))
  let notes=if meta.is_blind{()}else{(
    if g("author_bio")!=""{g("author_bio")},
    if g("author_bio")=="" and authors.len()>0{
      let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(n=>n not in (none,"")).dedup()
      if units.len()>0{units.join("；")}
    },
    if g("funding")!=""{g("funding")},
    if has("acknowledgements"){s("acknowledgements")},
  ).filter(x=>x!=none)}
  if authors.len()>0{
    full([#authors.map(a=>a.name).join("　")#if notes.len()>0{
      footnote(numbering:_=>"*",notes.join(linebreak()))
    }],font:zh-kai,size:12pt,where:right,gap:lead)
  }else if notes.len()>0{footnote(numbering:_=>"*",notes.join(linebreak()))}
  if notes.len()>0{counter(footnote).update(0)}
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:2em),above:pitch,below:pitch,{
      double-rule()
      v(6pt)
      set text(font:zh-kai,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      if has("abstract"){[#text(font:zh-sans)[内容提要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("　")]}
      v(6pt)
      double-rule()
    })
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引言],[引 言],[引　言],[结语],[结 语],[结　语])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }
  if has("appendix"){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if has("abstract-en") or meta.keywords_en_list.len()>0{
    block(width:100%,above:pitch,below:pitch,{
      double-rule()
      v(6pt)
      set text(font:latin-serif,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      if has("abstract-en"){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Key Words: ]#meta.keywords_en_list.join(", ")]}
      v(6pt)
      double-rule()
    })
  }
}
