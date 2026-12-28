#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.2pt
  let pitch=16.4pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:185mm,height:260mm,margin:(inside:62.4pt,outside:42.4pt,top:65pt,bottom:52pt),binding:left,columns:2,numbering:none,
    header-ascent:16pt,header:context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},counter(page).display("1")))
  set columns(gutter:14.7pt)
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
    let n=if h.numbering==none{[]}else if h.numbering==nfmt {nfmt(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:if h.level==1{zh-sans}else{zh-serif},weight:"bold",size:if h.level==1{11.5pt}else{size},[#n#h.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40%,stroke:.35pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let field(label,value)=if value not in (none,[], ""){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#value]
    })
  }
  let front={
    full(meta.title,font:zh-sans,size:24pt,weight:"bold",where:right,gap:lead)
    if g("subtitle")!=""{full([— #g("subtitle")],size:14pt,weight:"bold",where:right,gap:lead)}
    if authors.len()>0{full([文◎#authors.map(a=>a.name).join("　")],font:zh-kai,size:12pt,where:right,gap:pitch)}
    if has("abstract") or meta.keywords_list.len()>0{
      pad(right:64pt,{
        set text(font:zh-kai,size:9.2pt,top-edge:9.2pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt)
        if has("abstract"){
          block(width:100%,above:lead,below:lead,grid(columns:(auto,1fr),gutter:4pt,
            text(font:zh-sans,weight:"bold")[摘　要：],s("abstract")))
        }
        if meta.keywords_list.len()>0{
          block(width:100%,above:lead,below:0pt,grid(columns:(auto,1fr),gutter:4pt,
            text(font:zh-sans,weight:"bold")[关键词：],meta.keywords_list.join("；")))
        }
      })
    }
  }
  place(top,scope:"parent",float:true,clearance:pitch,front)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图示])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set text(size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  set table(stroke:.4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if not meta.is_blind and g("funding")!=""{
    footnote(numbering:n=>[])[项目来源：#g("funding")]
    counter(footnote).update(0)
  }
  s("body")
  if has("appendix"){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let lang = meta.at("lang", default:"zh-CN")
    let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
  if not meta.is_blind{
    let info=authors.map(a=>[
      #a.name#if a.affiliation_list.len()>0{[：#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
      #if a.at("email",default:"") not in (none,""){[，#a.email]}
    ]).join("；")
    if authors.len()>0 or g("author_bio")!=""{
      field([作者信息：],if authors.len()==0{g("author_bio")}else{[#info#if g("author_bio")!=""{[；#g("author_bio")]}]})
    }
    field([联系方式：],g("contact"))
    if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){full(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join("　"),font:latin-serif,where:center)}
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  }
}
