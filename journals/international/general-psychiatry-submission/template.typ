#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","review-copy","text-only","title-page","cover-letter")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  let paragraph-gap=20.7pt
  let art-type=g("article_type",d:"original-research")
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:h=>upper(h)
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:.5pt+black)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:none
  show footnote:f=>[#h(.2em) (#f.body)]
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4) + 1)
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ])))}
    if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-aims",[Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if present("abstract") or parts.any(x=>present(x.first())) or has(g("trial_registration")){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block([#strong(label): #s(k)])}}
      if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    }
    keywords()
  }
  let summary()={
    let parts=(("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-implications",[How this study might affect research, practice or policy]))
    if art-type in ("original-research","systematic-review","meta-analysis","editorial") or parts.any(x=>present(x.first())){
      block(width:100%,stroke:.6pt+black,inset:8pt,breakable:true,{
        for (k,label) in parts{block([#strong(upper(label)) #if present(k){linebreak();s(k)}],below:6pt)}
      })
    }
    if art-type=="methods-and-applications"{section("Learning points","learning-points")}
    if present("statistical-highlights"){section("Statistical highlights","statistical-highlights")}
  }
  let declarations()=if named{
    section("Author contributions","author-contributions")
    section("Acknowledgements","acknowledgements")
    heading(numbering:none)[Funding]
    if present("funding"){s("funding")}else if g("funding_status")=="none"{[No specific funding was received.]}
    section("Data availability statement","data-availability")
    section("Conflict of interest disclosure","conflicts")
    section("Ethics approval","ethics")
    section("Patient consent","consent")
    section("Permission to reproduce material","reproduction-permission")
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="appendix" or i>0{pagebreak(weak:true)}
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
        show heading.where(level:1):h=>block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — the table follows References.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately; its legend follows the references.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — the table follows References.\]]))}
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
      if (kind==table and ((i==0 and mode!="tables") or (i>0 and mode=="tables"))) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{[Figure]}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;table-body(r.body)}else if artwork{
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
  let supporting()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>"S"+str(n))
    set math.equation(numbering:n=>[(S#n)])
    s("supplement")
  }
  let main-text()={s("body");s("figures");s("tables")}
  if mode in ("figures","tables","legends"){
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture({s("abstract");main-text()},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Figure legends","figure-legends")}
  }else if mode=="supplement"{title(t:[Supporting information]);supporting();section("Supplementary material description","supplement-description");refs()}
  else if mode=="appendix"{title(t:[Appendices]);appendix()}
  else if mode=="cover-letter"{title();if named{identity();s("cover-letter")}}
  else if mode=="title-page"{title();if has(g("running_title")){block([*Running title:* #g("running_title")])};identity();declarations()}
  else{
    title()
    if named{identity()}
    if mode=="review-copy"{
      if has(g("running_title")){block([*Running title:* #g("running_title")])}
      declarations()
      pagebreak(weak:true)
    }
    abstract()
    summary()
    if mode=="review-copy"{main-text()}else{capture(main-text(),tables:true,images:mode=="text-only")}
    if art-type!="methods-and-applications"{section("Learning points","learning-points")}
    refs()
    if mode!="review-copy"{deferred(table)}
    if mode=="text-only"{deferred(image)}
    section("Figure legends","figure-legends")
    if named and mode!="review-copy" and ("author-contributions","acknowledgements","funding","ethics","consent","data-availability","conflicts","reproduction-permission").any(present){
      notice("Author statements are supplied on the separate title page.","作者声明随独立题页提交。","作者聲明隨獨立題頁提交。")
    }
    if present("appendix"){
      if mode=="review-copy"{appendix()}else{capture(appendix(),source-only:true,images:false);notice("Appendices are supplied separately.","附录另行提交。","附錄另行提交。")}
    }
    section("Supplementary material","supplement-description")
    if present("supplement"){
      if mode=="review-copy"{heading(numbering:none)[Supporting information];supporting()}
      else{capture(supporting(),source-only:true,images:false);notice("Supporting information is submitted separately.","补充材料另行提交。","補充資料另行提交。")}
    }
    if mode=="review-copy" and named{section("Cover letter","cover-letter")}
  }
}
