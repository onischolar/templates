#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.3pt
  let pitch=16pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:66.9pt,top:72pt,bottom:69pt),columns:2,
    numbering:"1",footer:context align(if calc.odd(counter(page).get().first()){right}else{left},text(font:latin-serif,size:10.3pt,[— #counter(page).get().first() —])))
  set columns(gutter:21.2pt)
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
    let n=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let fs=size
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if hd.level==1{center}else{left},
        pad(left:if hd.level==1{0pt}else{2em},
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
  show footnote.entry:set text(font:zh-serif,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(6pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  let front={
    v(60pt)
    full(meta.title,font:zh-sans,fs:31.3pt,weight:"regular",where:center,gap:15pt,sticky:true)
    if g("subtitle")!=""{full([——#g("subtitle")],font:zh-sans,fs:22pt,where:center,gap:8pt,sticky:true)}
    if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,fs:14.7pt,where:center,gap:22pt,sticky:true)}
    if has("abstract") or meta.keywords_list.len()>0{
      block(width:100%,above:25pt,below:14pt,{
        set text(font:zh-kai,size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:5.4pt,spacing:5.4pt,justify:true)
        if has("abstract"){grid(columns:(65pt,1fr),align:left+top,[#text(font:zh-strong)[［内容提要］]],s("abstract"))}
        if meta.keywords_list.len()>0{grid(columns:(65pt,1fr),align:left+top,[#text(font:zh-strong)[［关键词］]],meta.keywords_list.join("　"))}
      })
    }
  }
  let front-note()={
  if has-note{footnote(numbering:_=>[],[\* #notes.join(linebreak())])}
  }
  context{
    if query(footnote).len()>(if has-note{1}else{0}){
      set page(columns:1)
      front
      front-note()
    }else{
    place(top,scope:"parent",float:true,front)
      front-note()
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(gap:6pt)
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
  if authors.len()>0{
    let bios=if g("author_bio")!=""{g("author_bio")}else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).join("；")]}]).join("；")}
    full([#strong[作者简介：]#bios],font:zh-kai,fs:8.8pt)
    if g("contact")!=""{full([#strong[联系方式：]#g("contact")],font:zh-kai,fs:8.8pt)}
  }
  if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:12pt,weight:"bold",where:center,gap:pitch,sticky:true)}
}
