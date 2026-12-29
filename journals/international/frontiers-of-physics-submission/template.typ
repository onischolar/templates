#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none, "", [], [ ], ())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let mark(u)=numbering("a",orgs.position(v=>v==u)+1)
  let papersize=12pt
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,columns:1,numbering:"1",number-align:bottom+center)
  set columns(gutter:18pt)
  set text(font:latin-serif,size:papersize,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1.1")
  show heading.where(level:4):set heading(numbering:none)
  show heading:set text(size:papersize,weight:"bold")
  show heading:set block(above:lead+5pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:papersize)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:papersize)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let section(label,v)=if has(v){
    heading(level:1,numbering:none,outlined:false,label)
    v
    parbreak()
  }
  let required(label,v)={heading(numbering:none,outlined:false,label);if has(v){v;parbreak()}}
  let titlepage()={
    if has(meta.title){align(center,block(width:100%,text(size:16pt,weight:"bold",meta.title)))}
    if named and authors.len()>0{
      align(center,block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(mark).join(","))}
      ]).join([, ])))
      for (i,u) in orgs.enumerate(){align(center,[#super(numbering("a",i+1)) #u]);parbreak()}
      let designated=authors.filter(a=>a.at("corresponding",default:false))
      let emails=authors.filter(a=>has(a.at("email",default:"")))
      let contacts=if designated.len()>0{designated}else if emails.len()>0{(emails.first(),)}else{()}
      for a in authors{
        let email=a.at("email",default:"")
        let addr=a.at("address",default:"")
        if has(email) or has(addr){align(center,[#if a in contacts{[Corresponding author: ]}#a.name#if has(email){[ — #link("mailto:"+email,email)]}#if has(addr){[, #addr]}]);parbreak()}
      }
      for a in authors{
        if has(a.at("orcid",default:"")){[#a.name (ORCID: #a.orcid)];parbreak()}
        if has(a.at("note",default:"")){a.note;parbreak()}
        if has(a.at("present_address",default:"")){[Present address: #a.present_address];parbreak()}
      }
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:papersize,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):it=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(it.location()).first()). #it.body])
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
      s("appendix")
    }
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let graph()=if has(s("graphical-abstract")){
    heading(numbering:none,outlined:false)[Graphical abstract]
    {
      set figure(numbering:none,supplement:none)
      s("graphical-abstract")
    }
  }
  let declarations()={
    if named{section([Acknowledgments],s("acknowledgements"))}
    required([Funding],s(if named{"funding"}else{"funding-blind"}))
    required([Author contributions],s(if named{"author-contributions"}else{"author-contributions-blind"}))
    required([Competing interests],s(if named{"competing-interests"}else{"competing-interests-blind"}))
    section([Data availability],s(if named{"data-availability"}else{"data-availability-blind"}))
    section([AI disclosure],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
  }
  if mode=="title"{titlepage();declarations()}
  else if mode=="cover"{
    titlepage()
    section([Cover letter],s(if named{"cover-letter"}else{"cover-letter-blind"}))
  }else if mode=="graphic"{graph()}
  else if mode=="supplement"{
    supplement()
    refs()
  }else{
    titlepage()
    section([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    graph()
    s("body")
    section([Figures],s("figures"))
    section([Tables],s("tables"))
    appendix()
    declarations()
    refs()
    if named{
      if has(s("biography")) or has(s("author-biographies")){
        heading(numbering:none,outlined:false)[Author biographies]
        if has(s("biography")){s("biography")}
        if has(s("author-biographies")){s("author-biographies")}
      }
    }
    if has(s(if named{"cover-letter"}else{"cover-letter-blind"})){
      if mode=="complete"{pagebreak(weak:true);section([Cover letter],s(if named{"cover-letter"}else{"cover-letter-blind"}))}
      else{text(style:"italic")[The cover letter is supplied separately.];parbreak()}
    }
    if has(s("supplementary")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%,above:6pt,below:6pt,text(style:"italic",if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){"補充材料另行提交。"}else if meta.lang_code=="zh"{"补充材料另行提交。"}else{"Supplementary material is supplied separately."}))}
    }
  }
}
