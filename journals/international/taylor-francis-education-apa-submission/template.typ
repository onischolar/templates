#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let ep=g("journal_profile",d:"general")=="educational-psychologist"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:if ep{"us-letter"}else{"a4"},margin:1in,numbering:"1",number-align:top+right, header-ascent:0.5in)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center) if ep
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>if ep{[#strong[#it.body.]#h(.3em)]}else{it}
  show heading.where(level:5):it=>if ep{[#strong[#emph[#it.body.]]#h(.3em)]}else{it}
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if ep{top}else{bottom})
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>context{
    if ep and it.kind in (image,table){
      block(width:100%,sticky:it.position==top,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let decl(t,k)={
    let safe=k+"-blind"
    if named and available(k){sect(t,k)}
    else if available(safe){sect(t,safe)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions")
    sect("Declaration of interest statement","conflicts")
    sect("Author biographies","biography")
    if ep{heading(numbering:none)[Declaration of generative AI use];if available("ai-declaration"){s("ai-declaration")}}
  }
  let count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let af()={
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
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
  let supplementary()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();count();identity()}
  else if mode=="supplement"{title();supplementary();references()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
  else if mode=="cover"{title();if named{identity();sect("Cover letter","cover-letter")}}
  else{
    if named{title();count();identity();pagebreak(weak:true)}
    title();if not named{count()}
    af()
    if ep and available("abstract"){pagebreak(weak:true);title()}
    if ep{oni-run-in-headings(s("body"))}else{s("body")};sect("Tables","tables");sect("Figures","figures");sect("Figure captions","figure-legends")
    if not named{decl("Declaration of interest statement","conflicts")}
    decl("Ethics statement","ethics")
    decl("Data availability statement","data-availability")
    if not ep or not named{
      heading(numbering:none)[Declaration of generative AI use]
      if named and available("ai-declaration"){s("ai-declaration")}else if available("ai-declaration-blind"){s("ai-declaration-blind")}
    }
    references();appendix()
    if mode=="complete"{supplementary();sect("Graphical abstract","graphical-abstract");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
