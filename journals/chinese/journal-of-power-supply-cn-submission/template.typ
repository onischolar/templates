#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and indices.len()>0 {super(indices.join(","))}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let page-frame=(width:210mm,height:285mm,margin:(x:30mm,y:32.5mm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..page-frame,columns:1)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,leading:6pt,indent:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:indent,leading:leading,spacing:leading,justify:pos==left)
    align(pos,c)
  })
  let descriptors=(("doi","DOI"),("classification","中图分类号"),("document_code","文献标志码")).filter(((k,l))=>has(m(k)))
  if descriptors.len()>0 {
    line(descriptors.map(((k,l))=>[*#l：*#m(k)]).join([　　]),size:9pt,font:zh-serif,below:10pt)
  }
  line(meta.title,font:zh-strong,size:24pt,weight:"bold",pos:center,above:6pt,below:13pt,leading:12pt,sticky:true)
  if authors.len()>0 {line(names(),font:zh-kai,size:14pt,pos:center,below:5pt,sticky:true)}
  if units.len()>0 {line([（#addresses()）],font:zh-kai,pos:center,below:10pt,leading:5pt)}
  if signed and ("received","revised","accepted","online_date","funding","funding_en").any(k=>has(m(k))) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      let dates=(("received","收稿日期"),("revised","修回日期"),("accepted","录用日期"),("online_date","网络首发日期")).filter(((k,l))=>has(m(k)))
      if dates.len()>0 {block(dates.map(((k,l))=>[*#l：*#m(k)]).join("；"))}
      if has(m("funding")) {block([*基金项目：*#m("funding")])}
      if has(m("funding_en")) {block(text(font:latin-serif,m("funding_en")))}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {
    line([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],font:zh-kai,size:9pt,leading:4.5pt,indent:2em)
  }
  if meta.keywords_list.len()>0 {
    line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt,leading:4.5pt,indent:2em)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:8pt,below:12pt,leading:6pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line([( #addresses(en:true) )],font:latin-serif,size:9pt,pos:center,below:12pt)}
    if has(s("abstract-en")) {line([*Abstract:* #s("abstract-en")],font:latin-serif,size:9pt,leading:4.5pt,indent:2em)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,leading:4.5pt,indent:2em)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  let two=has(body) and (has(s("abstract")) or has(s("abstract-en")) or authors.len()>0 or has(m("title_en")))
  set page(..page-frame,columns:2) if two
  set columns(gutter:5mm)
  body
  if has(s("appendix")) {{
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
  if signed and has(s("acknowledgements")) {line([致谢：#s("acknowledgements")])}
  let refs=s("bibliography")
  if has(refs) {
    line([参考文献：],font:zh-strong,size:10.5pt,weight:"bold",above:7pt,sticky:true)
    render-bib(refs,size:9pt,leading:4pt,entry-spacing:4pt)
  }
  if signed and (has(m("author_bio")) or has(m("corresponding_bio")) or has(s("author-photo"))) {
    line([作者简介：],font:zh-strong,size:9pt,weight:"bold",above:6pt,sticky:true)
    if has(s("author-photo")) {
      show figure.where(kind:image): it=>it.body
      s("author-photo")
    }
    if has(m("author_bio")) {line(m("author_bio"),size:9pt,leading:4.5pt)}
    if has(m("corresponding_bio")) {line([通信作者：#m("corresponding_bio")],size:9pt,leading:4.5pt)}
  }
}
