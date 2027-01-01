#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let venue=if meta.at("target_journal",default:"eju")=="uio"{"Ultrasound International Open"}else{"Ultraschall in der Medizin / European Journal of Ultrasound"}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  let fr=false
  let tr(e,f)=e
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:12pt,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong([#h.body. ])
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:f=>context block(width:100%,sticky:f.position==top,[#strong[#f.supplement #f.counter.display(f.numbering)] #f.body])
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:4pt,align:left+top)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(gap:6pt,clearance:12pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,text(size:12pt,weight:"regular",meta.title)))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push(tr("Corresponding author","Auteur correspondant"))}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")] }])
    }
    section(tr("Contact details","Coordonnées"),"contact-details")
  }
  let appendix()=if present("appendix"){{
    set heading(supplement:tr([Appendix],[Annexe]),numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:12pt,below:lead,sticky:true,align(center,strong([#tr("Appendix","Annexe") #counter(heading).display(h.numbering). #h.body])))
    s("appendix")
  }}
  show footnote.entry:e=>context{if mode in ("figures","tables","legends") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and (images or not source-only)) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          let mark=if f.kind==table{if fr{[Tableau #n après les références.]}else{[Tab. #n is supplied in the separate table file.]}}else{if fr{[La figure #n est fournie séparément.]}else{[Fig. #n is supplied separately.]}}
          block(width:100%,above:6pt,below:6pt,mark)
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,tr([An uncaptioned table is supplied in the separate table file.],[Tableau sans titre après les références.]))}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{tr([Figure legends],[Légendes des illustrations])}else{tr([Table legends],[Titres des tableaux])})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and (mode!="tables" or i>0)) or (artwork and (i>0 or mode=="complete"))){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Tab.]} #r.n] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        if mode!="complete" and has(caption){table-body(caption)}
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:none))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))};if r.note!=none{table-body(block(r.note))}
    }
  }
  let method-info()={
    let sub(t,k)=if present(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    if has(meta.at("trial_registration",default:"")){block([Study registration: #meta.trial_registration])}
    sub("Reporting guideline","reporting-guideline")
    sub("Ethics approval",if named{"ethics"}else{"ethics-blind"})
    sub("Informed consent",if named{"consent"}else{"consent-blind"})
    sub("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let body()={
    let b=s("body")
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let mi=pieces.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)}
    let di=pieces.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Discussion],[DISCUSSION],[Discussion and conclusions]))
    let dstop=if di==none{none}else{range(di+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)}
    let limitations()=if present("study-limitations"){block([#strong[Study limitations:] #s("study-limitations")])}
    oni-run-in-headings({for (i,x) in pieces.enumerate(){if stop!=none and i==stop{method-info()};if dstop!=none and i==dstop{limitations()};x};if stop==none{method-info()};if dstop==none{limitations()}},levels:(4,5))
    s("figures");s("tables");appendix()
  }
  let typ=meta.at("article_type",default:"research")
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr([References],[Références]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let field(t,k)=if has(meta.at(k,default:"")){block([#strong(t): #meta.at(k,default:"")])}
  let titlepage()={
    let kinds=(research:"Original Article",review:"Review",guideline:"Guidelines",technical:"Technical Developments",rapid:"Rapid Communication",letter:"Letter to the Editor")
    if has(meta.title){block(kinds.at(typ,default:"Original Article"))}
    title();identity()
    if named{
      field("Corresponding postal address","correspondence_address")
      field("Telephone","correspondence_phone")
      if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}
      section("Author note","author-note")
    }
  }
  let abstract(all:false)={
    let pairs=(("Purpose","abstract-background"),("Materials and Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
    if typ!="letter" or all{
      if present("abstract") or pairs.any(((_,k))=>present(k)){
        heading(numbering:none)[Abstract];s("abstract")
        for (label,k) in pairs{if present(k){if typ in ("review","guideline","letter"){s(k);parbreak()}else{block([#strong(label): #s(k)])}}}
      }
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }
  }
  if mode=="title"{titlepage();abstract();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary captions","supplementary-caption");refs();return}
  if mode in ("figures","tables","legends"){
    capture(body(),source-only:true,tables:true,images:true)
    if mode=="figures"{deferred(image,artwork:true)}else if mode=="tables"{deferred(table,artwork:true);section("Table legends","table-legends")}else{deferred(image,captions-only:true);section("Additional figure legends","figure-legends")}
    return
  }
  if mode=="complete"{titlepage();abstract(all:true)}else{
    if named{identity()}
    if has(meta.title) and not (present("body") or present("abstract") or present("figures") or present("tables") or present("appendix") or present("bibliography") or present("bib_manual") or meta.keywords_list.len()>0){title()}
    else if has(meta.title) or present("abstract") or meta.keywords_list.len()>0 or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(present){
      if typ=="letter"{block([The title accompanies the submission as metadata.]);if present("abstract") or meta.keywords_list.len()>0{block([Letters do not include an abstract or keywords. These are retained in the complete review copy.])}}else{block([Title, abstract and keywords accompany this manuscript as submission metadata.])}
    }
  }
  if present("body"){counter(footnote).update(0)}
  capture(body(),tables:true,images:true)
  section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
  section("Additional notes","notes")
  if named{section("Acknowledgments","acknowledgements")}
  if present("body") or present("funding") or present("funding-blind") or present("conflicts") or present("conflicts-blind"){
    heading(numbering:none)[Financial support];s(if named{"funding"}else{"funding-blind"})
    heading(numbering:none)[Conflict of Interest];s(if named{"conflicts"}else{"conflicts-blind"})
  }
  section("Consent for publication",if named{"consent-publication"}else{"consent-publication-blind"})
  section("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"})
  refs()
  if mode=="complete"{
    deferred(image,captions-only:true);section("Additional figure legends","figure-legends")
    deferred(table,artwork:true);section("Table legends","table-legends");deferred(image,artwork:true)
  }else{
    context if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){block([Figure captions accompany the separate image submission.])}
    if present("table-legends"){block([Table legends are included in the separate table file.])}
  }
  if present("supplement") or present("supplementary-caption"){if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplement");section("Supplementary captions","supplementary-caption")}else{block([Supplementary material is supplied separately.])}}
}
