#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:12pt,below:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<amsu-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<amsu-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("amsu-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("amsu-table-symbol").step()
        context{
          let n=counter("amsu-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<amsu-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<amsu-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Figure]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){if t==meta.title{block(g("article_type",d:"Research Article"))};block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(width:100%,align(center,authors.map(a=>{
      let marks=a.at("affiliation_list",default:()).map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(x=>numbering("a",x+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}#if corr!=none and a==corr{super[\*]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
    }).join([, ])))
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block([#a.name: #v])}}}
    if corr!=none{block([Corresponding author: #corr.name #corr.at("email",default:"")])}
    for (l,v) in (([Telephone],g("correspondence_phone")),([Fax],g("correspondence_fax")),([Postal address],g("correspondence_address"))){if has(v){block([#l: #v])}}
    if has(g("author_degrees")){block([Academic degrees: #g("author_degrees")])}
    section("contact-details",[Correspondence]);section("author-note",[Author note]);section("prior-presentation",[Prior presentation])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let abstract()={
    let kind=g("article_type",d:"Research Article")
    let intro=(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])
    let method=(s("abstract-study-design"),s("abstract-methods")).filter(has).join([ ])
    let conclusion=s("abstract-conclusions")
    let parts=((if kind=="Case Report"{[Introduction and importance]}else{[Background]},intro),(if kind=="Case Report"{[Presentation of case]}else{[Methods]},if kind=="Case Report"{(s("abstract-case-presentation"),method).filter(has).join([ ])}else{method}),([Results],s("abstract-results")),([Discussion],s("abstract-discussion")),([Conclusions],conclusion),([Case presentation],if kind!="Case Report"{s("abstract-case-presentation")}else{none}))
    if has(s("abstract")) or parts.any(p=>has(p.last())){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (l,v) in parts{if has(v){if kind=="Review Article"{v}else{[*#l:* #v]};parbreak()}}
    }
    if not named and has(s("trial-registration-blind")){block([*Trial registration:* #s("trial-registration-blind")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let main-content()={
    let body=s("body")
    let body-layout(c)=c
    let reporting=s("reporting-guidelines")
    let method-field(k,label)=if has(s(k)){block(width:100%,sticky:true,strong(label));s(k);parbreak()}
    let description()={method-field(safe("animal-care"),[Animal care]);method-field("reporting-guidelines",[Reporting guidelines]);method-field(safe("ai-declaration"),[AI disclosure])}
    if has(body) and (has(reporting) or has(s(safe("animal-care"))) or has(s(safe("ai-declaration")))){
      let items=body.at("children",default:(body,))
      let i=items.position(x=>x.func()==heading and x.depth<=2 and x.body in ([Methods],[METHODS],[Materials and Methods],[Material and methods],[Material and Methods],[Study Design and Methods],[Study design and methods],[Patients and Methods],[Research Design and Methods],[Methodology],[Methods and Materials],[Protocol Design and Methods]))
      if i==none{body-layout(body);description()}else{
        let next=range(i+1,items.len()).find(j=>items.at(j).func()==heading and items.at(j).depth<=items.at(i).depth)
        let stop=if next==none{items.len()}else{next}
        body-layout(items.slice(0,stop).join());description();body-layout(items.slice(stop).join())
      }
    }else if has(body){body-layout(body)}else{description()}
    section(safe("consent-publication"),[Consent for publication])
    if not named{section("data-availability-blind",[Data availability])}
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<amsu-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- insert ")#f.supplement#if n!=none{[ #n]}#text(" about here ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<amsu-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<amsu-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    set par(leading:if kind==image and not display{15.6pt}else{lead},spacing:if kind==image and not display{15.6pt}else{lead})
    let items=query(<amsu-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if mode=="complete"{art-caption(image,x.n,x.caption)}else if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if x.caption!=none{art-caption(kind,x.n,x.caption)}
      if (not display or kind==table or mode=="complete") and x.translated!=none{block(x.translated)}
      if (not display or (mode=="complete" and kind==image)) and x.note!=none{block(x.note)}
      if (not display or kind==table or mode in ("figures","complete")) and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let title-disclosures()=if named{
    heading(numbering:none)[Acknowledgements]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}else if g("no_assistance",d:false){[Assistance with the study: none.];parbreak()}
    heading(level:2,numbering:none)[Financial support and sponsorship]
    if has(s("funding")){s("funding");parbreak()}else if g("no_funding",d:false){[Financial support and sponsorship: none.];parbreak()}
    heading(level:2,numbering:none)[Conflicts of interest]
    if has(s("conflicts")){s("conflicts");parbreak()}else if g("no_competing_interests",d:false){[Conflicts of interest: none.];parbreak()}
  }
  let declarations()=if has(s("body")) or has(s("abstract")) or ("ethics","consent","funding","conflicts").any(k=>has(s(safe(k)))){
    heading(numbering:none)[Disclosures]
    for (key,label,absent,statement) in (("ethics",[Ethical approval],"no_ethics_required",[Ethical approval was not required.]),("consent",[Patient or volunteer consent],"no_consent_required",[Patient or volunteer consent was not required.]),("funding",[Sources of funding],"no_funding",[No funding was received.]),("conflicts",[Conflict of interest disclosure],"no_competing_interests",[No conflicts of interest.])){
      heading(level:2,numbering:none,label)
      if has(s(safe(key))){s(safe(key));parbreak()}else if named and g(absent,d:false){statement;parbreak()}
    }
  }
  let cover-disclosures()=if named{
    for (key,label) in (("trial-registration",[Research registration unique identifying number]),("data-availability",[Data availability statement]),("author-contributions",[Author contribution])){
      heading(numbering:none,label);if has(s(key)){s(key);parbreak()}
    }
    section("conflicts",[Conflicts of interest])
  }
  if mode=="title"{set page(numbering:"1");title();ident();title-disclosures()}
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="visual"{set page(numbering:none);show figure.where(kind:image):f=>f.body;s("graphical-abstract")}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter");cover-disclosures()}}
  else if mode in ("figures","legends","tables"){
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplemental Digital Content]);title();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    if named{
      page(numbering:"1",{
        title();ident();title-disclosures()
      })
      if ("abstract","abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions","body","appendix","bibliography","bib_manual").any(k=>has(s(k))){
        {set par.line(numbering:none);block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
      }
    }else{{set par.line(numbering:none);title()}}
    abstract()
    section("abbreviations",[Abbreviations])
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    declarations()
    if named{section("preprint",[Preprint statement])}
    if g("article_type",d:"Research Article")=="Experimental Research"{appendix()}
    refs()
    if g("article_type",d:"Research Article")!="Experimental Research"{appendix()}
    section("reporting-checklist",[Reporting checklist])
    context if mode=="complete" and query(<amsu-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    context if mode!="complete" and (query(<amsu-art>).any(m=>m.value.kind==image) or has(s("figure-legends"))){pagebreak(weak:true);art(image)}
    if mode=="complete"{
      context if query(<amsu-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      section("figure-legends",[Additional figure legends])
      section("highlights",[Highlights]);section("graphical-abstract",[Graphical abstract]);section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      if named{section("cover-letter",[Cover letter]);cover-disclosures()}
    }else{
      if has(s("highlights")){block([Highlights are supplied separately.])}
      if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if named and ("cover-letter","data-availability","author-contributions","trial-registration").any(k=>has(s(k))){block([The cover letter contains the submission disclosures.])}
    }
  }
}
