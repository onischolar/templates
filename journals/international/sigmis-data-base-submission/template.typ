#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:(x:none,y:.5pt),inset:5pt)
  show:oni-figures
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt,meta.title)))
  let sec(h,k)=if has(s(k)){heading(level:1,numbering:none,h);s(k)}
  let visible(h,k)=sec(h,if named{k}else{k+"-blind"})
  let byline()=if named{
    set par(first-line-indent:0pt,spacing:6pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(u.name)}}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("fax",default:"")){if has(v){block(v)}}
    }
    if has(g("correspondence_address")){block([*Correspondence address:* #g("correspondence_address")])}
  }
  let cover()={
    title()
    if named{
      heading(level:1,numbering:none)[Cover Letter]
      if has(s("cover-letter")){s("cover-letter")}
      sec([Fit with the journal],"cover-scope")
      sec([Prior publications and presentations],"prior-publications")
      sec([Preferred Senior Editor(s)],"preferred-editors")
      sec([Suggested or opposed reviewers],"suggested-reviewers")
      heading(level:1,numbering:none)[Author contact information]
      byline()
      if has(s("author-contact-details")){s("author-contact-details")}
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let refs()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt,hanging-indent:.5in)}
  if part=="cover-letter"{cover();return}
  if part=="complete" and named{cover();pagebreak(weak:true)}
  {
    set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document",number-align:left)
    show par.line:set text(size:8pt)
    title()
    if named and part!="complete"{byline()}
    sec([Abstract],"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if has(s("body")){s("body")}
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    if named{sec([Acknowledgments],"acknowledgements")}
    visible([Funding],"funding")
    visible([Author contributions],"author-contributions")
    visible([Declaration of competing interests],"competing-interests")
    visible([Ethical considerations],"ethics-statement")
    visible([AI disclosure],"ai-disclosure")
    visible([Data availability],"data-availability")
    refs()
    appendix()
  }
  if part=="complete"{sec([Supplementary material],"supplement")}
  else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
