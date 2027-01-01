#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let typ=meta.at("article_type",default:"research")
  let short=typ in ("brief","commentary","correspondence")
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("pheno-table-note").update(0)
    {
      show footnote:f=>{
        counter("pheno-table-note").step()
        context{let mark=numbering("a",counter("pheno-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pheno-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<pheno-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{
    let starts=query(<pheno-supplement-start>)
    let original-hidden=mode=="supplement" and short and starts.len()>0 and query(selector(footnote).before(starts.first().location())).any(f=>f.location()==e.note.location())
    if not original-hidden and not query(<pheno-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<pheno-independent-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Article",review:"Review",protocol:"Protocol",brief:"Brief Communication",commentary:"Commentary",correspondence:"Correspondence",perspective:"Perspective");block(width:100%,below:4pt,text(style:"italic",labels.at(meta.at("article_type",default:"research"),default:"Research Article")))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (t,k) in (("Funding","funding"),("Competing Interests","conflicts"),("Author Contributions","author-contributions"),("Ethics Approval","ethics"),("Consent to Participate","consent"),("Consent for Publication","consent-publication")){
      heading(numbering:none,t);s(key(k));parbreak()
    }
    heading(numbering:none)[Data, Material and/or Code Availability]
    for (t,k) in (("Data Availability","data-availability"),("Materials Availability","materials-availability"),("Code Availability","code-availability")){if present(key(k)){block([*#t:* #s(key(k))])}}
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){heading(numbering:none)[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  let source()={
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=key(k)
        if present(field){heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  section("Procedure","procedure");section("Troubleshooting","troubleshooting");section("Anticipated results","anticipated-results")
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  }
  let capture-short(body,source-only:false)={
    counter("pheno-short-order").update(0)
    state("pheno-inside-figure",false).update(false)
    counter("pheno-extra-image").update(0);counter("pheno-extra-table").update(0)
    let record-art(kind,n,body,title,translated,note,footnotes,supplement,keep)={
      counter("pheno-short-order").step()
      context{
        let order=counter("pheno-short-order").get().first()
        if order==1{if not source-only{keep}}
        else{
          let c=counter(if kind==image{"pheno-extra-image"}else{"pheno-extra-table"})
          c.step()
          context{
            let sn=c.get().first()
            pdf.artifact([#metadata((kind:kind,sn:sn,n:n,body:body,title:title,translated:translated,note:note,footnotes:footnotes,supplement:supplement))<pheno-extra>])
            if not source-only{block(width:100%,above:5pt,below:5pt,[#if n!=none{[#supplement #n]}else{if kind==table{[Additional table]}else{[Additional figure]}} is supplied as Supplementary #if kind==table{[Table]}else{[Figure]} S#sn.])}
          }
        }
      }
    }
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        record-art(f.kind,n,if p==none{f.body}else{p.body},title,if p==none{none}else{p.translated},if p==none{none}else{p.note},if p==none{[]}else{p.footnotes},f.supplement,{state("pheno-inside-figure",false).update(true);f;state("pheno-inside-figure",false).update(false)})
      }else if not source-only{f}
    }
    show table:t=>context{if state("pheno-inside-figure",false).get(){t}else{record-art(table,none,t,none,none,none,[],[Table],t)}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("pheno-independent-note").update(0)
    {
      show footnote:f=>{
        counter("pheno-independent-note").step()
        context{let mark=numbering("a",counter("pheno-independent-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pheno-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<pheno-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let extra-art()=context{
    let entries=query(<pheno-extra>).map(m=>m.value)
    for r in entries{
      if r.kind==table{
        figure(r.body,kind:table,caption:r.title,numbering:n=>[S#r.sn],supplement:[Supplementary Table])
      }else{
        block(width:100%,sticky:true,[#strong[Supplementary Figure S#r.sn.] #if r.title!=none{r.title}])
        r.body
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
    counter(figure.where(kind:image)).update(entries.filter(r=>r.kind==image).len())
    counter(figure.where(kind:table)).update(entries.filter(r=>r.kind==table).len())
  }
  let supplement(include-extra:false)={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if include-extra{extra-art();context if query(<pheno-extra>).len()>0 and present("supplement"){pagebreak(weak:true)}};s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block([Phenomics]);identity();if short{capture-short(source(),source-only:true);[#metadata(none)<pheno-supplement-start>];counter(footnote).update(0)};supplement(include-extra:short);references();return}
  title-page();abstract();section("Abbreviations","abbreviations")
  counter(footnote).update(0)
  if mode=="main" and short{capture-short(source())}else{source()}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
