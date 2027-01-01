#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"article")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:.5in,all:false))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:27.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set par(first-line-indent:0pt,justify:true,leading:lead)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt,first-line-indent:0pt,justify:true)
  show footnote.entry:e=>context{if not query(<fls-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("fls-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<fls-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<fls-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }


  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    p.captions
    v(5pt,weak:true)
    table-body(p.body)
    if p.note!=none{block(p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title-block(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,strong(t))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
      for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Department","department"),("Location","location"),("Address","address"),("Present address","present_address"),("Author note","note")){
        let x=a.at(key,default:"")
        if has(x){block([#lab: #x])}
      }
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Title note","source-note")
  }
  let title-page()={
    let types=(article:"Article",book-review:"Book review",essay-review:"Essay review",reflection:"Reflection or commentary",creative:"Creative content",approved-case-note:"Case note")
    block([Article type: #types.at(typ,default:"Article")])
    title-block();identity()
  }
  let abstract()={
    if available("book-review-details"){s("book-review-details");parbreak()}
    let keys=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if keys.any(available){heading[Abstract];keys.filter(available).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
  }
  let notes-and-disclosures()={
    if named{
      {set text(size:10pt,top-edge:1em,bottom-edge:0pt);set par(leading:13pt,spacing:13pt,justify:true);show heading:set text(size:10pt);show heading:set block(above:23pt,below:23pt);sect("Acknowledgements","acknowledgements");sect("Funding","funding")}
      for (label,key) in (("Competing interests","conflicts"),("Ethical approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Authors’ contributions","author-contributions"),("Assistive AI use","ai-declaration")){sect(label,key)}
    }else{
      for (label,key) in (("Competing interests","conflicts-blind"),("Ethical approval","ethics-blind"),("Funding","funding-blind"),("Data availability","data-availability-blind"),("Authors’ contributions","author-contributions-blind"),("Assistive AI use","ai-declaration-blind"),("Title note","source-note-blind")){sect(label,key)}
    }
    sect("Notes","notes")
  }
  let refs()={
    let entries=s("bib_entries")
    let primary-types=("legal_case","bill","hearing","legislation","regulation","treaty","interview","personal_communication","manuscript")
    let primary=entries.filter(e=>e.type in primary-types)
    let regular=entries.filter(e=>e.type not in primary-types)
    if regular.len()>0 or available("bib_manual"){
      heading(numbering:none)[References]
      if available("bib_manual"){s("bib_manual");parbreak()}
      oni-bib-default(mode:"hanging",hanging-indent:.5in,entry-spacing:lead,leading:lead,entries:regular)
    }
    if mode=="complete" and primary.len()>0{
      heading(numbering:none)[Primary sources]
      oni-bib-default(mode:"hanging",hanging-indent:.5in,entry-spacing:lead,leading:lead,entries:primary)
    }else{
      for e in primary{if e.target!=none{[#metadata(none)#label(e.target)]}}
    }
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];content}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:27.6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }


  let body()={
    oni-run-in-headings(s("body"),levels:(4,5))
    sect("Figures","figures");sect("Tables","tables");appendix()
  }
  let supplement()={
    title-block(t:[Supplementary information]);title-block()
    if named{identity()}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-page()}
  else if mode=="cover"{title-page();if named{sect("Cover letter","cover-letter");sect("Assistive AI use","ai-declaration")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    if named and authors.len()>0{title-page();if available("body"){pagebreak(weak:true);title-block()}}else{title-block()}
    abstract();body();notes-and-disclosures();refs()
    sect("Figure captions","figure-legends");sect("Table captions","table-legends")
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])};if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}}
  }
}
