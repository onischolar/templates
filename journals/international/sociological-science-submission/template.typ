#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("complete","manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let leading=if g("line_spacing")=="double"{15.6pt}else{8.7pt}
  set par(first-line-indent:(amount:.5in,all:true),leading:leading,spacing:leading,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[#strong(a.name)#if has(mark(a)){super(mark(a))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    section("Correspondence","contact-details")
    section("Present address","present-address")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let ai()={
    let own=if named{s("ai-declaration")}else{s("anonymous-ai-declaration")}
    let other=s("ai-declaration-blind")
    heading(numbering:none)[AI disclosure]
    if has(own){own}
    if has(other){if has(own){parbreak()};other}
    if not has(own) and not has(other){
      if g("ai_status")=="none"{[No generative AI was used.]}
      else{[AI disclosure not provided.]}
    }
  }
  if mode=="supplement"{
    title(t:[Online supplement]);title();s("supplement")
    if present("supplement"){refs()}
  }else{
    title();identity()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    s("body")
    s("tables")
    s("figures")
    if named{
      section("Author note","author-note")
      section("Acknowledgments","acknowledgements")
      section("Funding","funding")
      section("Conflict of interest","conflicts")
      section("Ethics approval","ethics")
      section("Data availability","data-availability")
      section("Author contributions","author-contributions")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Reproducibility package","replication-package")
    }else{
      section("Ethics approval","anonymous-ethics")
      section("Ethics approval","ethics-blind")
      section("Conflict of interest","anonymous-conflicts")
      section("Data availability","anonymous-data-availability")
      section("Consent","consent-blind")
      section("Reproducibility package","replication-package-blind")
    }
    section("Notes","notes")
    refs()
    appendix()
    if mode=="complete"{section("Online supplement","supplement")}
    else if present("supplement"){block(width:100%,[Additional material is supplied as a separate online supplement.])}
    ai()
  }
}
