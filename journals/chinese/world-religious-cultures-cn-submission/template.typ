#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=16.3pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.28pt,height:807.87pt,margin:(x:87.64pt,top:76pt,bottom:64pt),
    numbering:none,header:context align(if calc.odd(here().page()){right}else{left},
      text(size:9pt,font:zh-serif,if calc.odd(here().page()){meta.title}else{[世界宗教文化]})),
    footer:context align(if calc.odd(here().page()){right}else{left},
      text(font:latin-serif,size:10pt,str(counter(page).get().first()))))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let v=p.last()
    if p.len()==1{[#numbering("一",v)、]}
    else if p.len()==2{[（#numbering("一",v)）]}
    else if p.len()==3{[#v. ]}
    else{[（#v）]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else if hd.numbering==section {section(..counter(heading).at(hd.location()))} else {[#numbering(hd.numbering,..counter(heading).at(hd.location())) ]}
    let fs=size
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(left,
        pad(left:2em,
          text(font:if hd.level < 3{zh-sans}else{zh-serif},
            weight:if hd.level < 3{"bold"}else{"regular"},size:fs,
            top-edge:fs,bottom-edge:0pt,[#n#hd.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  let circ(n)=if n <= 20{numbering("①",n)}else{str(n)}
  let notes=(
    if not meta.is_blind and g("funding")!=""{g("funding")},
    if not meta.is_blind and has("acknowledgements"){s("acknowledgements")},
  ).filter(x=>x!=none)
  let has-note=notes.len()>0
  
  set footnote.entry(separator:line(length:38%,stroke:.4pt),gap:2pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(6pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  let mark=if has-note{footnote(numbering:_=>"*",notes.join(linebreak()))}else{[]}
  full([#meta.title#if g("subtitle")==""{mark}],font:zh-serif,fs:20pt,weight:"bold",where:right,gap:14pt,sticky:true)
  if g("subtitle")!=""{full([——#g("subtitle")#mark],font:zh-serif,fs:20pt,
      weight:"bold",where:right,gap:10pt,sticky:true)}
  if authors.len()>0{full([#authors.map(a=>a.name).join("　")　⊙],font:zh-kai,fs:12pt,
      where:right,gap:14pt,sticky:true)}
  let abstract-row(name,c)=if c not in (none,[],""){
    block(width:100%,above:0pt,below:0pt,pad(x:14pt,{
      set text(font:zh-fangsong,size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:50pt,leading:5.5pt,spacing:5.5pt,justify:true)
      [#text(font:zh-sans,weight:"bold")[#name：]#c]
    }))
  }
  if has("abstract"){abstract-row("内容提要",s("abstract"))}
  if meta.keywords_list.len()>0{abstract-row("关 键 词",meta.keywords_list.join("　"))}
  if authors.len()>0{
    let bio=if g("author_bio")!=""{g("author_bio")}else{
      authors.map(a=>[#a.name#if a.affiliation_list.len()>0{
        [，#a.affiliation_list.map(u=>u.name).dedup().join("；")]
      }]).join("；")
    }
    abstract-row("作者简介",bio)
    if g("contact")!=""{abstract-row("联系方式",g("contact"))}
  }
  if g("classification")!=""{abstract-row("中图分类号",g("classification"))}
  if has("abstract") or meta.keywords_list.len()>0 or authors.len()>0{v(pitch)}
  show quote.where(block:true):q=>block(width:100%,inset:(left:4em),text(font:zh-kai,size:10pt,q.body))
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:10pt,lang:"en")
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:12pt,
      weight:"bold",where:center,gap:pitch,sticky:true)}
    let a=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>a.name_en)
    if a.len()>0{full(a.join(", "),font:latin-serif,where:center,sticky:true)}
    if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    let bios=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>{
      let u=a.affiliation_list.map(x=>x.at("name_en",default:"")).filter(x=>x not in (none,""))
      [#a.name_en#if u.len()>0{[, #u.join("; ")]}]
    })
    if bios.len()>0{full([#strong[About the Authors:] #bios.join("; ")],font:latin-serif)}
  }
}
