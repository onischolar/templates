#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(x)=block(width:100%,above:6pt,below:6pt,text(style:"italic",x))
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Additional author information","author-information")
    sect("Contact details","contact-details")
    sect("Present address details","present-address")
    sect("Author biographies","author-biography")
  }
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-objectives","abstract-background","abstract-method","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if keys.any(available){heading(numbering:none)[ABSTRACT];set par(first-line-indent:0pt);keys.filter(available).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      {
        for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        bits.slice(start,stop).join()
      }
    }
  }


  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show:oni-figures
  let supplemental()=if available("supplement"){
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
    if available("supplementary-caption"){sect("Supplementary captions","supplementary-caption")}
  }else{sect("Supplementary captions","supplementary-caption")}
  let private-info()=if named{
    for (t,k) in (("Acknowledgments","acknowledgements"),("Disclosure statement","conflicts"),("Funding","funding"),("Ethics","ethics"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Permissions","permissions"),("AI use disclosure","ai-declaration")){sect(t,k)}
  }
  if mode=="title"{title();ident();private-info()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();supplemental()}
  else if mode=="references"{refs()}
  else{
    title()
    if named{ident()}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    abstract()
    counter(heading).update(0)
    s("body");s("tables");s("figures");sect("Additional figure captions","figure-legends")
    if named{private-info()}else{
      for (t,k) in (("Disclosure statement","conflicts-blind"),("Funding","funding-blind"),("Ethics","ethics-blind"),("Data availability","data-availability-blind"),("AI use disclosure","ai-declaration-blind")){sect(t,k)}
    }
    sect("Notes","notes")
    refs()
    appendix()
    if mode=="complete"{supplemental();if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){notice([Supplementary material is supplied separately.])}
      if named and available("cover-letter"){notice([The cover letter accompanies the submission.])}
    }
  }
}
