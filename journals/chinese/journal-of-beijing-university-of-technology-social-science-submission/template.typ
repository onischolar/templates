#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("1"))
  let figure-layout(p)={
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{6pt}else{0pt},{
      set text(font:if p.above{zh-strong}else{zh-serif},size:9pt,weight:if p.above{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  }
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>0{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:56.7pt,right:56.7pt,top:72pt,bottom:63.8pt),header-ascent:10%,header:context{
    set text(size:9pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    stack(dir:ttb,spacing:1pt,
      align(center,[北京工业大学学报（社会科学版）]),
      align(center,text(font:latin-serif,size:8pt)[JOURNAL OF BEIJING UNIVERSITY OF TECHNOLOGY (Social Sciences Edition)]),
      if here().page()==1{stack(dir:ttb,spacing:0pt,box(width:100%,height:4pt,stroke:(bottom:.8pt)),box(width:100%,height:2pt,stroke:(bottom:.35pt)))})
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:19.8pt,spacing:19.8pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(30.3pt-size,4pt),spacing:calc.max(30.3pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([收稿日期：#f("received")])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")){info.push([作者简介：#f("author_bio")])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){info.push([作者联系信息：#contact])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let first-note=if info.len()>0{[#footnote(numbering:_=>[],info.join(parbreak()))]}
  // The official title begins approximately 120 pt from the A4 top edge.
  v(36pt)
  row([#meta.title#first-note],size:22pt,font:zh-strong,bold:true,a:center,sticky:true,space:16pt)
  counter(footnote).update(0)
  if has(f("subtitle")){row([——#f("subtitle")],font:zh-sans,size:12pt,a:center,sticky:true)}
  row(authorline(),size:12pt,font:zh-fangsong,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:9pt,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要：] #s("abstract")],size:9pt,font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：] #meta.keywords_list.join("；")],size:9pt,font:zh-serif)}
  if has(f("clc")) or has(f("document_code")) or has(f("doi")) {
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}#if has(f("doi")){h(2em);[#strong[DOI：]#f("doi")]}],size:9pt)
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  let hnum(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:hnum)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:16.3pt,spacing:16.3pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:10pt,below:15pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and it.body in ([引言],[前言]){
      counter(heading).update(0)
      block(width:100%,sticky:true,it.body)
    }else{it}
  }
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:2):it=>pad(left:21pt,it)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading.where(level:3):set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):it=>pad(left:21pt,it)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")) {oni-figures(s("body"),layout:figure-layout)}
  if has(s("appendix")){
    {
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
        oni-figures(run.join(),layout:figure-layout)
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
    }
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,font:zh-serif)}
  if has(s("bibliography")){
    row([参考文献],font:zh-sans,bold:true,size:10.5pt,a:left,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:15.6pt,hanging-indent:2em)
  }
  // English summary follows the references in the submission guide.
  row(f("title_en"),font:latin-serif,size:16pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:10.5pt,bold:false,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    row([(#eu.join("; "))],font:latin-serif,size:9pt,a:center,sticky:true)
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:146mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}

}
