#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(good).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let field(c,font:zh-serif,size:11pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  field(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if authors.len()>0 {field(authors.map(a=>a.name).join("　"),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {field([（#units.join("；")）],size:10.5pt,pos:center)}
  if good(s("abstract")) {field([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if good(m("title_en")) {field(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if good(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {field([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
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
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):it=>context {
    let parts=oni-parts(it)
    let width=measure(it.body,width:156mm).width
    show figure.caption:c=>context block(width:width,sticky:true,{
      let mark=if c.numbering!=none {[#c.supplement#c.counter.display(c.numbering)]}else{[]}
      let label-width=measure(mark).width
      grid(columns:(label-width,1fr,label-width),align:(left,center,right),gutter:3pt,mark,c.body,[])
      if parts.translated!=none {
        align(center, text(font:latin-serif, parts.translated))
      }
    })
    it
  }
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top,stroke:.6pt)
  set table.cell(stroke:.6pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if good(s("appendix")) {{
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
  if signed and good(s("acknowledgements")) {field([致谢：#s("acknowledgements")])}
  if good(s("bibliography")) {
    field([参考文献],font:zh-strong,size:12pt,above:10pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if signed {
    for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("postal_contact","通信地址"),("contact_phone","联系电话"),("contact_email","电子邮箱"),("corresponding_info","通信作者")) {
      if good(m(k)) {field([#l：#m(k)],size:10.5pt)}
    }
    if not good(m("contact_email")) {
      let contacts=authors.filter(a=>good(a.at("email",default:""))).map(a=>[#a.name：#a.email])
      if contacts.len()>0 {field([电子邮箱：#contacts.join("；")],size:10.5pt)}
    }
  }
}
