#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:n=>[〔#n〕])
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,fs:12pt,face:zh-serif,where:left,weight:"regular")=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  let number-heading(..nums)={
    let a=nums.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n.]}
    else{[（#n）]}
  }
  set heading(numbering:number-heading,supplement:none)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:h=>if h.level==1{align(center,h)}else{align(left,block(inset:(left:2em),h))}
  row(meta.title,fs:22pt,where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,where:center)}
  // The initial submission includes a contents list, not a paginated TOC.
  context{
    let hs=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.outlined)
    if hs.len()>0{
      align(center,block(width:76%,stroke:.5pt,inset:12pt,above:12pt,below:12pt,{
        set text(size:10.5pt,top-edge:10.5pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
        align(center,strong[目　次])
        for h in hs{
          align(left,link(h.location(),[#number-heading(..counter(heading).at(h.location()))#h.body]))
          parbreak()
        }
      }))
    }
  }
  if has(slot("abstract")){row([#strong[内容摘要：]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("　")],fs:11pt)}
  if has(get("title_en")){row(get("title_en"),face:latin-serif,fs:14pt,where:center,weight:"bold")}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){heading(numbering:none,outlined:false)[附录];slot("appendix")}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    heading(numbering:none,outlined:false)[参考文献]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:10.5pt,top-edge:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if authors.len()>0{
    pagebreak(weak:true)
    row([作者信息],fs:18pt,where:center,weight:"bold")
    row([论文题名：#meta.title])
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      row([作者：#a.name#if has(a.at("name_en",default:"")){[（#a.name_en）]}])
      if units.len()>0{row([工作单位：#units.join("；")])}
      if has(a.at("email",default:"")){row([E-mail：#a.email])}
    }
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("contributions")){row([作者贡献：#get("contributions")])}
    if has(get("funding")){row([基金项目：#get("funding")])}
    if has(get("contact")){row([联系方式：#get("contact")])}
    if has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  }
}
