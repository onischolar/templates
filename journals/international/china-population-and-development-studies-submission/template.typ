#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:1in,bottom:1in,x:1.25in),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:3.6pt,spacing:5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<cpds-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("cpds-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<cpds-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<cpds-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }

  let artwork(p)=if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  let title-block(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if keys.any(available){block(width:100%,[*Abstract:* #keys.filter(available).map(s).join([ ])])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let author-details()={
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
      for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Department","department"),("Location","location"),("Mailing address","address"),("Present address","present_address"),("Author note","note")){
        let x=a.at(key,default:"")
        if has(x){block([#lab: #x])}
      }
    }
    sect("Author note","author-note")
    sect("Contact details","contact-details")
  }
  let disclosures()={
    heading(numbering:none)[Competing interests]
    if available("conflicts"){s("conflicts")}
    sect("Acknowledgement","acknowledgements");sect("Funding","funding")
    sect("Data availability","data-availability");sect("Ethical approval","ethics")
    sect("Authors’ contributions","author-contributions")
    sect("Consent to participate","consent-participate");sect("Consent for publication","consent-publication")
    sect("Materials availability","materials-availability");sect("Code availability","code-availability")
  }
  let title-page()={
    title-block()
    abstract()
    if named{
      author-details();disclosures()
      sect("Authors’ short biographies","author-biography")
      if available("author-photo"){
        heading(numbering:none)[Authors’ photographs]
        set figure(numbering:none)
        s("author-photo")
      }
    }
  }
  let refs()={
    let entries=s("bib_entries")
    if entries.len()>0 or available("bib_manual"){
      heading(numbering:none)[References]
      if available("bib_manual"){s("bib_manual");parbreak()}
      oni-bib-default(mode:"hanging",hanging-indent:.5in,entry-spacing:5.25pt,leading:3.6pt,entries:entries.map(e=>if e.lang=="zh"{( ..e, body:e.body+[ (in Chinese)])}else{e}))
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
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }

  let body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Data and methods],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let ai()=sect("Use of generative AI",key)
    oni-run-in-headings(items.enumerate().map(((i,x))=>if stop!=none and i==stop{ai()+x}else{x}).join(),levels:(4,5))
    if stop==none{ai()}
    sect("Figures","figures");sect("Tables","tables");appendix()
    if not named{
      for (label,key) in (("Funding","funding-blind"),("Competing interests","conflicts-blind"),("Data availability","data-availability-blind"),("Ethical approval","ethics-blind"),("Materials availability","materials-availability-blind"),("Code availability","code-availability-blind")){sect(label,key)}
    }
  }
  let supplement()={
    title-block(t:[Supplementary information]);title-block()
    block([China Population and Development Studies])
    if named{author-details()}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{show:oni-figures.with(layout:artwork);title-page()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();s("cover-letter")}}
  else if mode=="supplement"{show:oni-figures.with(layout:artwork);supplement();refs()}
  else{
    if named{
      {show:oni-figures.with(layout:artwork);title-page()}
      if available("body"){pagebreak(weak:true);title-block()}
    }else{title-block();if g("abstract_in_main",d:false) or mode=="complete"{abstract()}else if available("abstract") or meta.keywords_list.len()>0{block([Abstract and keywords accompany the submission on a separate title page.])}}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    {show:oni-figures.with(layout:artwork);body()};refs();sect("Figure captions","figure-legends");sect("Table captions","table-legends")
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the submission separately.])};if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}}
  }
}
