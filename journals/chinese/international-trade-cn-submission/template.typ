#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let names(en:false)=au.map(a=>a.at(if en{"name_en"}else{"name"},default:""))
    .filter(has).join(if en{", "}else{"　"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>if en{tr(u).name_en}else{u})
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:10.5pt,pitch:15.75pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:90.1pt,top:72pt,bottom:72pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  if named and (au.len()>0 or ("author_details","correspondence","contact","funding","column").any(k=>has(g(k)))){
    if has(g("column")){row([拟投专栏：#g("column")],size:14pt,pitch:21pt,below:32pt)}
    row(meta.title,size:22pt,pitch:33pt,where:center,below:24pt)
    row(names(),size:14pt,pitch:21pt,where:center,below:22pt)
    for a in au{
      let us=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if us.len()>0{row([#a.name：#us.join("；")],size:14pt,pitch:21pt)}
    }
    if has(g("author_details")){row(g("author_details"),size:14pt,pitch:21pt,below:15pt)}
    if has(g("correspondence")){row([通讯作者：#g("correspondence")],size:14pt,pitch:21pt,below:15pt)}
    if has(g("contact")){row([联系作者：#g("contact")],size:14pt,pitch:21pt,below:15pt)}
    if has(g("funding")){row([课题来源：#g("funding")],size:14pt,pitch:21pt)}
    pagebreak()
  }
  row(meta.title,size:22pt,pitch:33pt,where:center,below:28pt,sticky:true)
  if has(s("abstract")){row([#strong[内容摘要：]#s("abstract")],indent:21pt,below:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("　")],indent:21pt,below:10.5pt)}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{[#(n.last()).]}
    else{[（#n.last()）]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-kai)
  show heading.where(level:2):set block(inset:(left:21pt))
  show heading.where(level:3):set block(inset:(left:21pt))
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:12pt,gap:4.5pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:15.75pt,below:15.75pt)
  set figure(gap:5.25pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:.4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([参考文献],font:zh-serif,where:left,size:10.5pt,above:15.75pt,below:5.25pt,sticky:true)
    set text(font:zh-fangsong)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or has(g("jel")){
    row(g("title_en"),font:latin-serif,where:center,size:16pt,pitch:24pt,above:23pt,below:8pt,sticky:true)
    row(names(en:true),font:latin-serif,size:12pt,pitch:18pt,where:center,below:5pt,sticky:true)
    row(addresses(en:true),font:latin-serif,where:center,below:8pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt,pitch:13.5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:13.5pt)}
    if has(g("jel")){row([#strong[JEL Classification: ]#g("jel")],font:latin-serif,size:9pt,pitch:13.5pt)}
  }
}
