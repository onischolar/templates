#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(present).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    let marks=nums.join(",")
    if a.at("corresponding",default:false) {marks=marks+"*"}
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if marks!="" and (units.len()>1 or a.at("corresponding",default:false)) {super(marks)}]
  }).join(if en {", "}else{[，]})
  let affiliates(en:false)=units.enumerate().map(((i,u))=>{
    let v=records.find(a=>a.name==u and present(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let field(c,font:zh-serif,size:11pt,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  field(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if authors.len()>0 {field(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {field([（#affiliates()）],size:10.5pt,pos:center)}
  let front=()
  if signed {
    if present(m("received_date")) {front.push([收稿日期：#m("received_date")])}
    if present(m("funding")) {front.push([基金项目：#m("funding")])}
  }
  if front.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      front.join(linebreak())
    })
    counter(footnote).update(0)
  }
  if present(s("abstract")) {field([#text(font:zh-strong)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  if present(m("classification")) {codes.push([中图分类号：#m("classification")])}
  if present(m("document_type")) {codes.push([文献标志码：#m("document_type")])}
  if codes.len()>0 {field(codes.join("　"),size:10.5pt)}
  if present(m("title_en")) or present(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if present(m("title_en")) {field(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {field(names(en:true),font:latin-serif,size:11pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {field(affiliates(en:true),font:latin-serif,size:10.5pt,pos:center)}
    if present(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {field([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if present(s("appendix")) {{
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
  if signed and present(s("acknowledgements")) {field([致谢：#s("acknowledgements")])}
  if present(s("bibliography")) {
    field([参考文献],font:zh-strong,size:12pt,above:10pt,sticky:true)
    render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if signed and present(m("corresponding_bio")) {field([通信作者简介：#m("corresponding_bio")],size:10.5pt,above:6pt)}
  if signed and not present(m("corresponding_bio")) {
    let cs=authors.filter(a=>a.at("corresponding",default:false) and present(a.at("email",default:"")))
    if cs.len()>0 {field([通信作者：#cs.map(a=>[#a.name，#a.email]).join("；")],size:10.5pt)}
  }
}
