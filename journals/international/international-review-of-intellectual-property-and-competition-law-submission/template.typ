#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.8pt,spacing:7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set par(first-line-indent:0pt,leading:3.8pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:12pt,below:7pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context{if query(<iic-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("iic-table-note").update(0)
    {
      show footnote:f=>{
        counter("iic-table-note").step()
        context{
          let n=counter("iic-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<iic-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<iic-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Fax","fax"),("Email","email"),("ORCID","orcid"),("Present address","present_address")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("note",default:"")){footnote(numbering:n=>[],a.note)}
    }
    sect("Contact details","contact-details")
    if available("author-note"){footnote(numbering:n=>[],s("author-note"))}
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let article-kind-title()=block(text(style:"italic",("article":"Article","opinion":"Opinion","report":"Report","case-note":"Case note","book-review":"Book review").at(g("article_type",d:"article"),default:"Article")))
  let front()={
    if available("abstract"){heading(numbering:none)[Abstract];block(width:100%,below:15.6pt,s("abstract"))}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Acknowledgments","acknowledgements")

    
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    sect("Author biography","biography")
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()={
    let entries=slots.at("bib_entries",default:())
    let cases=entries.filter(e=>e.type=="legal_case")
    if cases.len()>0 {
      heading(numbering:none)[References]
      s("bib_manual")
      oni-bib-default(mode:"hanging",entries:entries.filter(e=>e.type!="legal_case"),hanging-indent:0pt,leading:3.8pt,entry-spacing:7pt)
      heading(numbering:none)[Cited cases]
      oni-bib-default(mode:"hanging",entries:cases,hanging-indent:0pt,leading:3.8pt,entry-spacing:7pt)
    }else if available("bib_manual") or available("bibliography"){
      heading(numbering:none)[References]
      if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:7pt,entry-spacing:7pt,hanging-indent:0pt)}
      else{s("bib_manual")}
    }
  }
  if mode=="title"{article-kind-title();title();ident();front();if named{private();public()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    article-kind-title()
    title()
    if named{ident();counter(footnote).update(0);if available("body") and authors.len()>0{pagebreak(weak:true)}}
    front()
    s("body")
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    private()
    public()
    if not named{sect("AI use disclosure","ai-disclosure-blind");sect("AI use statement","ai-declaration-blind")}
    sect("Legal cases","legal-cases");sect("Legislation","legislation")
    manual()
    if available("appendix"){pagebreak(weak:true);counter(heading).update(0);set heading(numbering:"A.1");set figure(numbering:n=>"A."+str(n));counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};a}
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(size:10pt,style:"italic",[Cover letter is supplied separately.]))}
    }
  }
}
