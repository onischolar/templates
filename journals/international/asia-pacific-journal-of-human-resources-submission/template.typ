#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(font:latin-sans,size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let table-mark(n)=("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4)+1)
  let table-notes(body) = context {
    let owner=here()
    counter("apjhr-table-note").update(0)
    {
      show footnote:f=>{
        counter("apjhr-table-note").step()
        context {
          let mark=table-mark(counter("apjhr-table-note").get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<apjhr-table-note>]
        }
      }
      body
    }
    context for m in query(<apjhr-table-note>).filter(m=>m.value.owner==owner){block(width:100%,above:4pt,grid(columns:(auto,1fr),column-gutter:3pt,align:top+left,super(m.value.mark),m.value.body))}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{oni-figure-layout((..p,body:table-notes(p.body)))}else{oni-figure-layout(p)})
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:false,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if units.len()>0{linebreak();units.join("; ")}#if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}#if has(a.at("email",default:"")){linebreak();a.email}#if has(a.at("address",default:"")){linebreak();a.address}])
      if a.at("corresponding",default:false){
        block([*Correspondence:* #a.name#for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted().join(", ")])}
  let abstract()={
    section("Abstract","abstract")
    keywords()

  }
  let declarations()={
    section("Funding","funding")
    section("Authors’ contributions","author-contributions")
    section("Conflict of interest","conflicts")
    if not present("conflicts") and g("conflict_status")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare no conflict of interest.]}
    section("Data availability statement","data-availability")
    section("Ethical statement","ethics")
    if not present("ethics") and g("ethics_status")=="not-applicable"{heading(numbering:none)[Ethical statement];[Not applicable.]}
    section("Acknowledgements","acknowledgements")
    section("Permission to reproduce material","permission")
    section("Patient consent","consent")
    section("Trial registration","trial-registration")
    section("AI use in acknowledgements","ai-declaration")
  }
  let short-title()=if has(g("short_title")){block([*Short title:* #g("short_title")])}
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="appendix" or i>0{pagebreak(weak:true)}
      let letter=numbering("I",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("I.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("I.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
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
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n approx here]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — artwork is submitted separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table approx here]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if kind==table and (mode!="tables" or i>0) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;table-notes(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}

      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let note-counter=counter("apjhr-endnote")
  set footnote.entry(separator:none) if mode in ("manuscript","review-copy")
  show footnote.entry:e=>context{if not query(<apjhr-note>).any(x=>x.value.origin==e.note.location()) and not query(<apjhr-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let body-notes(x)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<apjhr-note>#link(label("apjhr-note-"+str(i)),super(str(i)))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<apjhr-note>).map(x=>x.value)
    if rows.len()>0 or present("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      for r in rows{block(width:100%,[#metadata(none)#label("apjhr-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  let main-text()={s("body");s("figures");s("tables")}
  if mode=="title"{title();short-title();if named{identity();declarations()}}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{identity();section("Originality statement","cover-originality");section("Authorship statement","cover-authorship");s("cover-letter")}}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<apjhr-table-note>).any(x=>x.value.loc==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Figure legends","figure-legends")}
  }
  else if mode=="appendix"{title(t:[Appendices]);body-notes(appendix());notes();refs()}
  else if mode=="supplement"{title(t:[Supplementary information]);s("supplement");refs()}
  else{
    if mode=="review-copy" and named and (people.len()>0 or ("funding","acknowledgements","conflicts").any(present)){title();short-title();identity();declarations();pagebreak(weak:true)}
    title()
    if named and mode!="review-copy"{identity()}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    abstract()
    body-notes(capture(main-text(),tables:true))
    section("AI use in methods","ai-declaration-blind")
    section("Key points","key-points")
    refs()
    notes()
    deferred(table)
    deferred(image)
    section("Figure legends","figure-legends")
    body-notes(appendix())
    if mode=="review-copy"{deferred(image,artwork:true);section("Supplementary information","supplement")}
    else if present("supplement"){notice("Supplementary information is submitted separately.","补充资料另交。","補充資料另交。")}
    if named and mode=="manuscript" and ("acknowledgements","funding","conflicts","ethics","data-availability","ai-declaration","cover-originality","cover-authorship","cover-letter").any(present){notice("Author declarations belong on the separate title page; the cover letter is submitted separately.","作者声明另列题名页，投稿信另交。","作者聲明另列題名頁，投稿信另交。")}
    if named and mode=="review-copy"{section("Originality statement","cover-originality");section("Authorship statement","cover-authorship");section("Cover letter","cover-letter")}
  }
}
