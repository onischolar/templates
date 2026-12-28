#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(none,"续表","续表"))
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addr(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt - size),spacing:6pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>[]
  row(meta.title,size:18pt,font:zh-sans,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-serif,a:center,sticky:true)}
  row(names(),font:zh-serif,size:12pt,a:center,sticky:units.len()>0)
  let u=addr()
  if u.len()>0{row([(#u.join("；"))],size:10.5pt,font:zh-serif,a:center,sticky:true)}
  if not meta.is_blind and has(p("funding")){row([#strong[基金项目：]#p("funding")],size:10.5pt)}
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){if has(p("clc")){h(2em)};[文献标识码：#p("document_code")]}],size:10.5pt)
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:10pt,font:latin-serif,a:center,sticky:true)}
  row(emph(names(trans:true)),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if x==0 or y==0{center+top}else{left+top},inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  let circle(n)=if n<=20 and n>0{str.from-unicode(0x245f+n)}else if n<=35 and n>20{str.from-unicode(0x3251+n - 21)}else if n<=50 and n>35{str.from-unicode(0x32b1+n - 36)}else{str(n)}
  let target(n)=label("qhmz-endnote-"+str(n))
  {
    set footnote(numbering:circle)
    show footnote:f=>context{
      let n=counter(footnote).at(f.location()).first()
      super(link(target(n),circle(n)))
    }
    if has(s("body")){s("body")}
    if has(s("appendix")){{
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
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  }
  context{
    let notes=query(footnote)
    if notes.len()>0{
      row([注释：],font:zh-sans,size:10.5pt,bold:true,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,breakable:true,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#circle(n)#target(n) #f.body]
        })
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-sans,size:10.5pt,bold:true,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:4pt,hanging-indent:2em)
  }
  if not meta.is_blind and (has(p("author_bio")) or has(p("correspondence")) or has(p("contact")) or has(p("author_contribution")) or mails.len()>0){
    pagebreak(weak:true)
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")],size:10.5pt)}
    if has(p("correspondence")) or mails.len()>0{row([#strong[通信作者：]#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}],size:10.5pt)}
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")],size:10.5pt)}
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:10.5pt)}
  }
}
