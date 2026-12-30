#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1.5in,header:context{let p=counter(page).get().first();if p>1{if calc.odd(p) and has(g("short_title")){align(left,text(size:10pt,g("short_title")))}else if calc.even(p) and named and has(g("short_author")){align(right,text(size:10pt,g("short_author")))}}},footer:context{if counter(page).get().first()>1{align(center,text(size:10pt,str(counter(page).get().first())))}})
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.25in,all:true),leading:2.4pt,spacing:2.4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"normal")
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
  show figure.caption:it=>context{
    if it.kind in (image,table){
      grid(columns:(60pt,1fr),gutter:0pt,align:left+top,strong([#it.supplement #it.counter.display(it.numbering)]),it.body)
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
  set math.equation(numbering:"(1)",number-align:left+horizon)
  set enum(numbering:"i.")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,text(size:14.4pt,weight:"bold",meta.title)))}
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
    
  }
  let count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let af()={
    set text(size:11pt)
    if available("abstract"){block(width:100%,inset:(x:0.25in),{set par(first-line-indent:0pt);[*Abstract* #s("abstract")]})}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:2.4pt,entry-spacing:2.4pt,hanging-indent:0.25in)}else{s("bib_manual")}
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
    title();count();if named and authors.len()>0{grid(columns:(1fr,1fr),gutter:8pt,align:center+top,..authors.map(a=>{let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup();block(width:100%,[#a.name#if units.len()>0{linebreak();emph(units.join("; "))}])}))}
    af()
    s("body");sect("Tables","tables");sect("Figures","figures");sect("Figure captions","figure-legends")
    if not named{decl("Declaration of interest statement","conflicts")}
    decl("Ethics statement","ethics")
    decl("Data availability statement","data-availability")
    if available("ai-declaration") or available("ai-declaration-blind"){
      heading(numbering:none)[Declaration of generative AI use]
      if named and available("ai-declaration"){s("ai-declaration")}else if available("ai-declaration-blind"){s("ai-declaration-blind")}
    }
    appendix();references();if named{identity()}
    if mode=="complete"{supplementary();sect("Graphical abstract","graphical-abstract");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
