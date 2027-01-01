#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  let foot=if named{g("title_note")}else{""}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set footnote(numbering:page-footnotes("①"))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show quote.where(block:true):q=>block(inset:(left:2em),{
    set par(first-line-indent:0pt)
    h(2em);q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left,sticky:false)=if has(c){block(width:100%,above:6pt,below:6pt,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:8pt,spacing:6pt,justify:where==left)
    align(where,c)
  })}
  let label-row(label,content)=if has(content){row([#strong(label) #content])}
  set heading(numbering:none)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  row([#meta.title#if has(foot){footnote(numbering:n=>"*",foot)}],fs:18pt,weight:"bold",where:center,sticky:true)
  if named and authors.len()>0{
    row(authors.map(a=>[#a.name#if corr!=none and a==corr{super("*")}]).join("　"),where:center,sticky:true)
    if units.len()>0{row(units.join("；"),fs:10.5pt,where:center)}
  }
  label-row([提要：],s("abstract"))
  if meta.keywords_list.len()>0{label-row([关键词：],meta.keywords_list.join("；"))}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  set table(align:left+top,inset:(x:5pt,y:4pt),stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let b=s("body")
  let first=if has(b){b.at("children",default:(b,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let offset=if first!=none and first.body in ([引言],[绪论],[导言],[前言],[Introduction]){1}else{0}
  let hn(..n)={let q=n.pos();let z=(q.first()-offset,)+q.slice(1);if z.len()==1{numbering("1.",..z)}else{numbering("1.1",..z)}}
  {
    counter(heading).update(0)
    set heading(numbering:hn,supplement:[节])
    b
  }
  if has(s("tables")){{show figure.where(kind:table):set figure(supplement:[附表]);s("tables")}}
  if has(s("figures")){{show figure.where(kind:image):set figure(supplement:[附图]);s("figures")}}
  if named{
    label-row([作者简介：],g("author_bio"))
    if corr!=none{
      let contacts=(corr.name,g("contact"),corr.at("address",default:""),corr.at("email",default:""),corr.at("phone",default:"")).filter(has).dedup()
      if contacts.len()>0{label-row([通讯作者：],contacts.join("；"))}
    }else{label-row([联系方式：],g("contact"))}
    label-row([资助信息：],s("funding"))
    if has(s("acknowledgements")){label-row([致谢：],s("acknowledgements"))}
  }
  if has(s("notes")){heading(numbering:none)[补充注释];s("notes")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[参考文献]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}else{s("bib_manual")}
  }
  if has(s("classical-sources")){heading(numbering:none)[引书目录];s("classical-sources")}
  if has(s("appendix")){{
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[附录])
    let ap=s("appendix")
    let parts=ap.at("children",default:(ap,))
    let starts=parts.enumerate().filter(((i,x))=>x.func()==heading and x.at("depth",default:1)==1).map(x=>x.first())
    let section(letter,body)={
      set figure(numbering:n=>letter+str(n))
      set math.equation(numbering:n=>"("+letter+str(n)+")")
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      body
    }
    if starts.len()==0{section("A",ap)}else{
      parts.slice(0,starts.first()).join()
      for (i,start) in starts.enumerate(){
        section(numbering("A",i+1),parts.slice(start,starts.at(i+1,default:parts.len())).join())
      }
    }
  }}
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
  if has(g("title_en")){row(g("title_en"),face:latin-serif,weight:"bold",fs:14pt,where:center,sticky:true)}
  if named{
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{row(en.join(", "),face:latin-serif,where:center)}
  }
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
}
