#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let links=people.map(a=>a.affiliation_list).flatten()
  let units=links.map(a=>a.name).filter(has).dedup()
  let unit-en(u)={
    let item=links.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item==none{none}else{item.name_en}
  }
  let name(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and idx.len()>0{super(idx.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-line(en:false)=units.enumerate().filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u)}else{u}]).join(if en{"; "}else{"；"})
  let full-front=has(s("abstract")) or has(s("abstract-en")) or has(p("title_en")) or people.len()>0 or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:20mm,y:22mm),columns:if full-front{1}else{2},numbering:"1",number-align:center+bottom)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",pos:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    row(meta.title,size:22pt,font:zh-serif,weight:"bold",below:12pt,sticky:true)
    if people.len()>0{row(people.map(a=>name(a)).join("　"),font:zh-kai,size:14pt,below:5pt)}
    if units.len()>0{row([（#unit-line()）],font:zh-kai,below:12pt)}
    if has(s("abstract")){row([#strong[摘　要] #s("abstract")],font:zh-fangsong)}
    if meta.keywords_list.len()>0{row([#strong[关键词] #meta.keywords_list.join("；")],font:zh-fangsong)}
    if has(p("clc")) or has(p("document_code")){
      row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(1em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}])
    }
    if has(p("title_en")){row(p("title_en"),size:16pt,font:latin-serif,weight:"bold",above:10pt,below:10pt,sticky:true)}
    let ens=people.filter(a=>has(a.at("name_en",default:none)))
    if ens.len()>0{row(ens.map(a=>name(a,en:true)).join(", "),font:latin-serif,style:"italic")}
    if units.any(u=>has(unit-en(u))){row([(#unit-line(en:true))],font:latin-serif,below:10pt)}
    if has(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if signed and has(p("author_bio")){row([#strong[作者简介] #p("author_bio")],above:8pt)}
    if signed and has(s("biography")){
      set figure(numbering:none)
      s("biography")
    }
  }
  if full-front{front}else{place(top,scope:"parent",float:true,clearance:8pt,front)}
  let note-items=(
    ("funding","基金项目",zh-serif),
    ("funding_en","Funding",latin-serif),
    ("correspondence","* Corresponding author e-mail",latin-serif),
    ("author_note","作者说明",zh-serif),
  )
  if signed and note-items.any(((k,l,f))=>has(p(k))){
    let note-content={
      line(length:36mm,stroke:.5pt)
      for (k,l,f) in note-items{
        if has(p(k)){row([#l: #p(k)],font:f,size:9pt,below:3pt)}
      }
    }
    place(bottom,float:true,clearance:8pt,note-content)
  }
  set page(columns:2) if full-front
  if has(s("contents-en")){
    row([Contents],font:latin-serif,weight:"bold",sticky:true)
    {
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:0pt,justify:false)
      s("contents-en")
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:15.75pt,below:5.25pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt)
  show figure.caption:set align(left)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table:set text(font:latin-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt)
  s("body")
  if signed and has(s("acknowledgements")){
    row([致谢],weight:"bold",sticky:true,above:5.25pt)
    s("acknowledgements")
  }
  if has(p("statement")){row([#strong[声明：]#p("statement")],above:5.25pt)}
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
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参 考 文 献],font:zh-strong,size:9pt,weight:"bold",pos:center,sticky:true,above:5.25pt)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  if has(s("graphical-abstract")){
    set page(columns:1)
    row([图文提要],weight:"bold",sticky:true,above:5.25pt)
    set figure(numbering:none)
    s("graphical-abstract")
  }
}
