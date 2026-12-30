#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none})
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Correspondence","correspondence")
  }
  let af()={
    let structured=(("abstract-background","Background"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if available("abstract") or structured.any(x=>available(x.first())){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,t) in structured{if available(k){block([#strong(t) #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let decs=(
    ("ethics","Ethics approval and consent to participate",false),
    ("consent-publication","Consent for publication",false),
    ("data-availability","Availability of data and materials",false),
    ("conflicts","Competing interests",false),
    ("funding","Funding",true),
    ("author-contributions","Authors’ contributions",true),
    ("acknowledgements","Acknowledgements",true),
  )
  let declarations()={
    let na=str(g("not_applicable_declarations")).split(regex("\\s*;\\s*"))
    heading(numbering:none)[Declarations]
    for (k,t,private) in decs{
      if named or not private{
        heading(level:2,numbering:none,t)
        let use=if named{k}else{k+"-blind"}
        if available(use){s(use)}else if k in na or t in na{[Not applicable]}
      }
    }
    let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
    sect("Use of generative AI",ai)
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];s("appendix")}
    else{
      if cuts.first()>0{bits.slice(0,cuts.first()).join()}
      for (i,start) in cuts.enumerate(){
        let stop=cuts.at(i+1,default:bits.len())
        heading(numbering:none,[Appendix #numbering("A",i+1). #bits.at(start).body])
        bits.slice(start+1,stop).join()
      }
    }
  }
  let supplement()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();ident()}
  else if mode=="cover"{title();if named{ident();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    title();ident();af()
    s("body");sect("Tables","tables");sect("Figures","figures");sect("Figure captions","figure-legends")
    sect("Abbreviations","abbreviations");declarations();refs();appendix()
    if mode=="complete"{supplement();if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
