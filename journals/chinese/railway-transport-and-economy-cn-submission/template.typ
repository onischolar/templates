#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let no(u)=str(units.position(x=>x==u)+1)
  let trans(u)=all.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or trans(u)!=none)).dedup().map(no)
    if has(name){
      let shown=if not en and name.match(regex("^[一-龥]{2}$"))!=none{name.clusters().join(" ")}else{name}
      [#shown#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    }
  }).filter(has).join("，")
  let addresses(en:false)={
    let list=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if list.len()>0{[(#list.join([；]))]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,x:22mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  let pitch=14.55pt
  let lead=pitch - 10.5pt
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,at:left,size:10.5pt,font:zh-serif,weight:"regular",gap:lead,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,pitch - size),spacing:lead,justify:at==left)
      align(at,c)
    })
  }
  let black(c)=text(font:zh-sans,c)
  if has(p("article_number")){row([#black[文章编号：]#p("article_number")])}
  row(meta.title,at:center,size:15pt,font:zh-sans,gap:10.5pt,sticky:true)
  if authors.len()>0{
    row(names(),at:center,size:12pt,font:zh-kai,sticky:true)
    row(addresses(),at:center,sticky:true)
  }
  if has(s("abstract")){row([#black[摘 要：]#s("abstract")],gap:8pt)}
  if meta.keywords_list.len()>0{row([#black[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) or has(p("doi")){
    row([#if has(p("clc")){[#black[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#black[文献标识码：]#p("document_code")]} #h(2em) #if has(p("doi")){[#black[DOI：]#p("doi")]}])
  }
  row(p("title_en"),at:center,font:latin-serif,weight:"bold",gap:10.5pt,sticky:true)
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,font:latin-serif,size:9pt,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,gap:8pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let secs(..ns)={
    let a=ns.pos()
    a.at(0)=a.first() - 1
    numbering("1.1",..a)
  }
  set heading(numbering:secs)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure:set block(width:100%,above:lead,below:lead)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  // The current submission guide explicitly calls for a full-line table.
  set table(stroke:.5pt,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show math.equation.where(block:true):set block(above:lead,below:lead)
  show math.equation.where(block:true):eq=>pad(left:2em,align(left,eq))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#black[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    block(sticky:true,above:lead,below:lead,black[参考文献：])
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:lead,hanging-indent:2em)}
  }
  if not meta.is_blind{
    if has(p("received_date")){row([#black[收稿日期：]#p("received_date")])}
    if has(p("funding")){row([#black[基金项目：]#p("funding")])}
    if has(p("author_bio")){row([#black[作者简介：]#p("author_bio")])}
    if has(p("correspondence")){row([#black[通信作者：]#p("correspondence")])}
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    let mail=if has(p("email")){p("email")}else{mails}
    if has(mail){row([E-mail: #mail])}
  }
  if has(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
