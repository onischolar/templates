#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover","supplement")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:17pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  let table-note-counter=counter("palass-table-note")
  show table:t=>if mode=="tables"{context{
    let owner=table-note-counter.get().first()
    table-note-counter.step()
    let local=counter("palass-note-"+str(owner))
    local.update(0)
    {
      show footnote:f=>context{
        local.step()
        context{
          let i=local.get().first()
          pdf.artifact([#metadata((owner:owner,index:i,location:f.location(),body:f.body))<palass-table-note>])
          super(numbering("a",i))
        }
      }
      t
    }
    context{
      for n in query(<palass-table-note>).map(m=>m.value).filter(v=>v.owner==owner){
        block(width:100%,above:6pt,below:6pt,[#super(numbering("a",n.index)) #n.body])
      }
    }
  }}else{t}
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{
    if not query(<palass-inline-note>).any(m=>m.value==e.note.location()) and not query(<palass-table-note>).any(m=>m.value.location==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}
  }
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,text(size:14pt,t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)={
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if has(a.at("present_address",default:"")){units.push("Current address: "+a.present_address)}
      units.dedup()
    }
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false) and a!=people.first(){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
  let abstract()={
    section("Abstract","abstract")
    keywords()
  }
  let declarations()={
    section("Funding","funding")
    heading(numbering:none)[Declaration of competing interest]
    if present("conflicts"){s("conflicts")}
    else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
    section("CRediT authorship contribution statement","author-contributions")
    section("Acknowledgements","acknowledgements")
  }
  let disclosure()={
    let keys=if named{("ai-declaration","ai-declaration-blind")}else{("ai-declaration-blind",)}
    let vals=keys.map(s).filter(has)
    if vals.len()>0{heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process];for v in vals{v;parbreak()}}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0{pagebreak(weak:true)}
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      {
        set heading(supplement:[Appendix],numbering:(..n)=>"S"+str(i+1)+if n.pos().len()>1{"."+n.pos().slice(1).map(str).join(".")}else{""})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix S#(i+1). #h.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let supp()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    {
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      appendix()
      section("Additional supporting material","supplement")
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true,inline:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if inline{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — the table is submitted separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — artwork is submitted separately.]))}
        }
      }else if not source-only{f}
    }
    if (tables and not inline) or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — the table is submitted separately.\]]))}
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
  let deferred(kind, artwork:false,captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if rows.len()>0 and not artwork and (kind==image or captions-only) {
      if mode!="legends"{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Table captions]}else{[Figure captions]})
    }
    for (i,r) in rows.enumerate(){
      if (kind==table and not captions-only and ((i==0 and mode!="tables") or (i>0 and mode=="tables"))) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:15.6pt,below:15.6pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if not captions-only{r.body}}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none and not captions-only{r.footnotes}
    }
  }
  let systematics()={
    if present("systematic-palaeontology"){
      section("Institutional abbreviations","institutional-abbreviations")
      heading(numbering:none)[Systematic palaeontology]
      {
        show heading:set align(center)
        s("systematic-palaeontology")
      }
    }else{section("Institutional abbreviations","institutional-abbreviations")}
  }
  let main-text()={
    show heading.where(level:1):h=>if h.body in ([Introduction],[INTRODUCTION]){[]}else{h}
    show footnote:f=>if mode=="review-copy"{f}else{context{
      pdf.artifact([#metadata(f.location())<palass-inline-note>])
      h(.25em);[(#f.body)]
    }}
    if g("systematics_position")=="start"{systematics()}
    s("body");s("figures");s("tables")
    if g("systematics_position")!="start"{systematics()}
  }
  let data-statement()={
    let vals=if named{("data-archiving","data-availability","data-archiving-blind","data-availability-blind").map(s).filter(has)}else{("data-archiving-blind","data-availability-blind").map(s).filter(has)}
    heading(numbering:none)[Data archiving statement]
    for v in vals{v;parbreak()}
  }
  if mode=="title"{title();if named{identity()}}
  else if mode=="cover"{if named{title();identity();section("Cover letter","cover-letter")}}
  else if mode in ("figures","tables","legends"){
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Figure legends","figure-legends")}
  }
  else if mode=="supplement"{title();if named{identity()};heading(numbering:none)[Supporting information];supp();refs()}
  else{
    title()
    if named{identity()}
    abstract()
    if mode=="review-copy"{capture(main-text(),tables:true,inline:true)}else{capture(main-text(),tables:true)}
    if named{declarations()}else{
      heading(numbering:none)[Declaration of competing interest]
      if present("conflicts-blind"){s("conflicts-blind")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
    }
    disclosure()
    if present("appendix") or present("supplement"){
      if mode=="review-copy"{heading(numbering:none)[Supporting information];supp()}
      else{notice("Supporting information is supplied separately.","支持资料另交。","支持資料另交。")}
    }
    data-statement()
    refs()
    if mode!="review-copy"{deferred(table,captions-only:true);deferred(image)}
    section("Figure legends","figure-legends")
    if mode=="review-copy" and named{section("Cover letter","cover-letter")}
  }
}
