#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let journal="Asia-Pacific Financial Markets"
  let leading=2pt
  let gap=4pt
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(width:155mm,height:235mm,margin:(left:18mm,right:18mm,top:19mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:gap,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  show raw.where(block:true):oni-raw-block
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:leading,spacing:5pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:5pt)
  let table-body(body)=context{
    let owner=here()
    let c=counter("apfm-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{
          let mark=numbering("a",c.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<apfm-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<apfm-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<apfm-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show:oni-figures.with(layout:p=>{
    let captions={
      p.words
      if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}
      else{p.captions}
    }
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title-block()=if has(title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",title))}
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    if selected.len()==0 and fallback!=none{selected=(fallback,)}
    for a in authors{
      block(width:100%,strong(a.name))
      let details=units(a)+("department","location","address","present_address","email","orcid","phone","fax").map(k=>a.at(k,default:"")).filter(has)
      if a in selected{details.push("Corresponding author")}
      if details.len()>0{block(width:100%,details.join("; "))}
    }
    if has(g("corresponding_fax")){block([Fax: #g("corresponding_fax")])}
    section("Contact details","contact-details")
  }
  let title-page()={
    title-block();identity()
    section("Title note",if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgments","acknowledgements");}
    if named{
      heading(numbering:none)[Declarations]
      section("Funding","funding")
      heading(level:2,numbering:none)[Conflict of interest]
      s("conflicts");parbreak()
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Author contributions","author-contributions")
      if available("data-availability"){heading(numbering:none)[Data availability];s("data-availability");parbreak()}
      section("Code availability","code-availability")
      section("Materials availability","materials-availability")
      section("Animal welfare","animal-welfare")
      section("Author note","author-note")
    }
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      s("abstract");parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted().join(" · ")])}
    if has(g("jel_codes")) or (not has(g("msc_codes")) and available("body")){block(width:100%,[*JEL classification:* #g("jel_codes")])}
    if has(g("msc_codes")){block(width:100%,[*MSC classification:* #g("msc_codes")])}
  }
  let declarations()=if not named{
    let data="data-availability-blind"
    if available(data){heading(numbering:none)[Data availability];s(data);parbreak()}
    section("Code availability","code-availability-blind")
    section("Materials availability","materials-availability-blind")
    section("Animal welfare","animal-welfare-blind")
    for (label,k) in (("Funding","funding-blind"),("Conflict of interest","conflicts-blind"),("Ethics approval","ethics-blind"),("Consent to participate","consent-participate-blind"),("Consent for publication","consent-publication-blind")){section(label,k)}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:leading,entry-spacing:gap,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let b=s("appendix")
    let bits=b.at("children",default:(b,))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];b}
    else{
      set heading(supplement:[Appendix],numbering:"A.1")
      counter(heading).update(0)
      show heading.where(level:1):h=>context{block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
      b
    }
  }
  let supplement()={
    title-block();block(journal);identity()
    heading(numbering:none)[Supplementary Information]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if mode!="complete"{section("Supplementary file captions","supplementary-caption")}
  }
  if mode=="supplement"{supplement();refs()}
  else if mode=="title"{title-page()}
  else{
    if named and (authors.len()>0 or ("acknowledgements","funding","conflicts","author-note","contact-details","ethics","author-contributions").any(available)){title-page();if available("body") or available("abstract"){pagebreak(weak:true);title-block()}}else{title-block()}
    abstract()
    section("Trial registration","trial-registration")
    let b=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    {
      let items=if has(b){b.at("children",default:(b,))}else{()}
      let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Data and Methodology],[Methodology]))
      let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
      let ai()=if available(key){heading(level:if mi==none{1}else{2},numbering:none)[AI use declaration];s(key);parbreak()}
      for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
      if stop==none{ai()}
    }
    s("tables");s("figures")
    section("Additional figure captions","figure-legends")
    appendix()
    declarations()
    section("Supplementary file captions","supplementary-caption")
    refs()
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block([Supplementary Information is supplied separately.])}
    }
  }
}
