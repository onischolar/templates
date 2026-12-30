#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:false),leading:1.8pt,spacing:1.8pt,justify:false)
  set heading(numbering:"1.1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  set enum(numbering:"i.")
  show quote.where(block:true):set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",c))
  let author-block()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
        if has(v){block([#lab: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if available("present-address"){sect("Present address details","present-address")}
    if available("author-note"){sect("Author note","author-note")}
  }
  let abs()={
    set par(first-line-indent:0pt)
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let decls()={
    let suffix=if named{""}else{"-blind"}
    for (lab,k) in (("Competing interests","conflicts"),("Data availability","data-availability"),("Ethics approval","ethics"),("AI use disclosure","ai-disclosure"),("AI use in research","ai-methods")){
      sect(lab,k+suffix)
    }
    if named{sect("Funding","funding");sect("Acknowledgements","acknowledgements");sect("Permissions","permissions")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Reference checking copy]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:3pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    set heading(numbering:none)
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(numbering:none)
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{title();author-block();abs();decls()}
  else if mode=="cover"{if named{title();author-block();decls();sect("Cover letter","cover-letter")}}
  else if mode=="references"{title();refs()}
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    if available("supplement"){s("supplement")}else{s("body")}
  }
  else{
    title()
    author-block()
    abs()
    s("body");s("tables");s("figures")
    sect("Figure legends","figure-legends")
    appendix()
    decls()
    if mode=="complete"{
      if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
      if available("supplement"){pagebreak(weak:true);sect("Supporting information","supplement")}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("bib_manual"){notice([Manually entered references are in the separate reference checking copy. This journal uses footnote citations.])}
      if available("supplement"){notice([Supporting information is supplied separately.])}
      if named and available("cover-letter"){notice([The cover letter is supplied separately.])}
    }
  }
}
