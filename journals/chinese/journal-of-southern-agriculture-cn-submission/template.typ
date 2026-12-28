#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults.with(table-align:left)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout: p=>{
    let body=if p.kind==image {align(center,p.body)}else{p.body}
    let captions=block(width:100%,sticky:p.above,align(if p.kind==table {left}else{center},p.captions))
    if p.above {
      p.words
      captions
      body
    }else{
      body
      captions
    }
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  let get(k) = slots.at(k,default:[])
  let p(k) = meta.at(k,default:"")
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let entries = authors.map(a=>a.affiliation_list).flatten()
  let units = entries.map(e=>e.name).filter(has).dedup()
  let en-unit(u) = {
    let match=entries.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if match!=none {match.name_en} else {""}
  }
  let author(a,english:false) = {
    let name=if english {a.name_en} else {a.name}
    let nums=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and nums.len()>0 {super(nums.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }
  let unit-list(english:false) = units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {super(str(i+1))}#if english {en-unit(u)} else {u}
  ]).join(if english {"; "} else {"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let front-row(content,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,content)
  })
  let notes=(("received","收稿日期"),("funding","基金项目"),("correspondence","通信作者"),("author_bio","第一作者")).filter(((k,l))=>has(p(k))).map(((k,l))=>[#strong[#l：]#p(k)])
  front-row([#meta.title#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,weight:"bold",where:center,below:8pt)
  if named and notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {front-row(authors.map(a=>author(a)).join("，"),size:12pt,where:center)}
  if units.len()>0 {front-row([（#unit-list()）],where:center,below:5pt)}
  if has(get("abstract")) {front-row([#strong[摘要：]#get("abstract")])}
  if meta.keywords_list.len()>0 {front-row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) {
    front-row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(1em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}])
  }
  if has(p("title_en")) or has(get("abstract-en")) or meta.keywords_en_list.len()>0 {
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")) {front-row(p("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,above:10pt,below:6pt)}
      let english-authors=authors.filter(a=>has(a.at("name_en",default:none)))
      if english-authors.len()>0 {front-row(english-authors.map(a=>author(a,english:true)).join(", "),font:latin-serif,size:11pt,where:center)}
      if units.any(u=>has(en-unit(u))) {front-row([(#unit-list(english:true))],font:latin-serif,size:10pt,where:center,below:5pt)}
      if has(get("abstract-en")) {front-row([#strong[Abstract:] #get("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {front-row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
      if named and has(p("funding_en")) {front-row([#strong[Foundation items:] #p("funding_en")],font:latin-serif)}
    }
  }
  let body=get("body")
  let first=body.fields().at("children",default:(body,)).find(c=>c.func()==heading and c.at("depth",default:1)==1)
  let has-intro=first!=none and first.body in ([引言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if has-intro {n.at(0) -= 1}
    numbering("1.1.1",..n)
  },supplement:[节])
  show heading:set block(sticky:true,above:7pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set block(sticky:true)
  show figure.caption.where(position:top):set align(left)
  show figure.caption.where(position:bottom):set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  body
  if named and has(get("acknowledgements")) {
    heading(numbering:none)[致谢]
    get("acknowledgements")
  }
  if has(get("bibliography")) or has(get("bib_manual")) {
    heading(numbering:none)[参考文献（References）]
    set text(size:10pt)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,hanging-indent:2em)
    }else{
      oni-bib-default(mode:"hanging",entries:slots.bib_entries.sorted(key:e=>e.at("order",default:e.index)),leading:5pt,hanging-indent:2em)
    }
  }
  if has(get("appendix")) {
    {
      let ap-content=get("appendix")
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
    }
  }
}
