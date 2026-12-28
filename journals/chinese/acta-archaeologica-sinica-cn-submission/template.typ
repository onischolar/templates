#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("〔1〕"))
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=11.5pt
  let pitch=20pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"— 1 —",number-align:right+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)　]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},text(font:zh-serif,size:if h.level==1{14pt}else{size},[#n#h.body]))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  let foot=counter(footnote)
  
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  full(meta.title,font:zh-sans,size:22pt,weight:"regular",where:center,gap:14pt)
  if g("subtitle")!=""{full([——#g("subtitle")],size:13pt,where:center,gap:8pt)}
  if authors.len()>0{
    full(authors.map(a=>a.name).join("　　"),font:zh-fangsong,size:15pt,where:center,gap:10pt)
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(n=>n not in (none,"")).dedup()
    if units.len()>0{full([（#units.join("；")）],size:9.5pt,where:center,gap:4pt)}
  }
  if has("abstract"){full([#strong[摘要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{full([#strong[关键词：]#meta.keywords_list.join("　")],size:10.5pt)}
  if g("show_contents")!=false{
    context{
      let hs=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      if hs.len()>0{
        full([目　次],font:zh-sans,size:12pt,where:center,gap:8pt)
        align(center,block(width:auto,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
          align(left,for h in hs{
            let n=counter(heading).at(h.location()).first()
            [#if number-text(numbering(h.numbering,..counter(heading).at(h.location()))).contains("附录"){numbering(h.numbering,..counter(heading).at(h.location()))}else{[ #numbering("一",n)　]}#h.body]
            linebreak()
          })
        }))
      }
    }
  }
  set figure(numbering:"一",gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if has("appendix"){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and g("funding")!=""{full([#strong[附记：]#g("funding")],size:10.5pt)}
  if not meta.is_blind and has("acknowledgements"){full([致谢：#s("acknowledgements")],size:9pt)}
  if not meta.is_blind and g("writer")!=""{full([执笔者　#g("writer")],font:zh-fangsong,size:10.5pt,where:right)}
  if not other-style and slots.at("bib_manual",default:none) not in (none,[],[ ],"") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if other-style and (slots.bib_entries.len() > 0 or slots.at("bibliography",default:none) not in (none,[],[ ],"") or slots.at("bib_manual",default:none) not in (none,[],[ ],"")) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(upper(g("title_en")),font:latin-serif,size:14pt,weight:"bold",where:center,gap:10pt)}
    let ens=authors.map(a=>a.at("name_en",default:"")).filter(n=>n not in (none,""))
    if ens.len()>0{full([#emph[by]],font:latin-serif,where:center);full(ens.join(", "),font:latin-serif,size:11pt,where:center)}
    if has("abstract-en"){full(s("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      full([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
  }
  if not meta.is_blind{
    if g("author_bio")!=""{full([作者简介：#g("author_bio")])}
    if g("contact")!=""{full([联系方式：#g("contact")])}
    for a in authors{
      if a.at("email",default:"") not in (none,""){full([#a.name　#a.email])}
    }
  }
}
