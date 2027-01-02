#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","conflicts","data-availability"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let swiss=g("manuscript_profile",d:"standard")=="swiss"
  let dez=g("manuscript_profile",d:"standard")=="dez"
  let named=not meta.is_blind and mode in ("manuscript","review-copy","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  let alpine=g("manuscript_profile",d:"standard")=="alpine"
  set page(paper:"a4",margin:if alpine{3cm}else{(left:21.5mm,right:21.5mm,top:27.5mm,bottom:27.5mm)},numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let neo=g("manuscript_profile",d:"standard")=="neobiota"
  let fossil=g("manuscript_profile",d:"standard")=="fossil-record"
  let zse=g("manuscript_profile",d:"standard")=="zse"
  let local(en,de,fr,it)=if alpine{(de:de,fr:fr,it:it).at(meta.lang_code,default:en)}else{en}
  let lead=if (zse and g("zse_double_spacing",d:false)) or (neo and g("neobiota_double_spacing",d:false)){15.6pt}else if fossil or zse or neo{8.7pt}else{1.8pt}
  let paragraph-gap=if (zse and g("zse_double_spacing",d:false)) or (neo and g("neobiota_double_spacing",d:false)){27.6pt}else if fossil or zse or neo{20.7pt}else{13.8pt}
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if ((zse and g("zse_line_numbers",d:false)) or (neo and g("line_numbers",d:true)) or swiss) and mode in ("manuscript","review-copy")
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:if neo{[Figure]}else{[Fig.]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ]) if neo
  show figure.caption:set par(first-line-indent:0pt,leading:if neo{1.8pt}else{lead},spacing:if neo{13.8pt}else{paragraph-gap})
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:if neo{none}else{.5pt+black})
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:if neo{1.8pt}else{lead},spacing:if neo{1.8pt}else{lead})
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
          let mark=("†","‡","§","|","¶","#").at(calc.rem(n - 1,6)) * (calc.floor((n - 1)/6) + 1)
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,if neo{t}else{strong(t)}))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,local([References],[Literatur],[Références],[Bibliografia]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([#strong(local([Keywords:],[Schlüsselwörter:],[Mots-clés :],[Parole chiave:])) #(if swiss or g("keyword_order",d:true){meta.keywords_list.sorted()}else{meta.keywords_list}).join(", ")])}
  let abstract()={
    let parts=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if present("abstract") or parts.any(x=>present(x.first())){
      heading(numbering:none,local([Abstract],[Zusammenfassung],[Résumé],[Riassunto]))
      if present("abstract"){s("abstract")}
      for (k,label) in parts{if present(k){block([#strong(label): #s(k)])}}
    }
    if present("abstract-en") or (alpine and meta.lang_code in ("de","fr","it")){heading(numbering:none)[English abstract];s("abstract-en")}
    keywords()
  }
  let declarations()={
    if named{
      section("Acknowledgements","acknowledgements")
      section("Consortium members","consortium-members")
      section("Author contributions","author-contributions")
      section("Funding","funding")
    }else if neo{
      section("Acknowledgements","acknowledgements-blind")
      section("Consortium members","consortium-members-blind")
      section("Author contributions","author-contributions-blind")
      section("Funding","funding-blind")
    }
    section("Ethics statement","ethics")
    heading(numbering:none)[Conflict of interest]
    if present("conflicts"){s("conflicts")}else if named and g("conflict_status")=="none"{[The authors declare no conflict of interest.]}
    section("Data resources","data-availability")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("1",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("1.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("1.1",i+1,n))])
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
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,local([\[Insert Table #n here — the table follows References.\]],[Tabelle #n folgt nach der Literatur.],[Le tableau #n figure après les références.],[La tabella #n segue la bibliografia.])))}
          else{block(width:100%,above:6pt,below:6pt,align(center,if fossil or zse or dez{[(FIGURE #n)]}else{local([Figure #n is submitted separately; its legend follows the references.],[Abbildung #n wird separat eingereicht; die Legende folgt nach der Literatur.],[La figure #n est fournie séparément ; la légende suit les références.],[La figura #n è fornita separatamente; la didascalia segue la bibliografia.])}))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,local([\[Insert table here — the table follows References.\]],[Die Tabelle folgt nach der Literatur.],[Le tableau figure après les références.],[La tabella segue la bibliografia.])))}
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
    set par(leading:1.8pt,spacing:13.8pt) if neo
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none,local([Figure legends],[Abbildungslegenden],[Légendes des figures],[Didascalie delle figure]))}
    for (i,r) in rows.enumerate(){
      if (kind==table and ((i==0 and mode!="tables") or (i>0 and mode=="tables"))) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{if zse or dez{[FIGURE]}else{[Figure]}}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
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
    if (swiss or dez) and kind==image and not artwork{
      if rows.len()==0{section("Figure legends","figure-legends")}else{s("figure-legends")}
    }
  }
  let main-text()={
    let body=s("body")
    let ai=if neo or swiss or dez{s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})}else{none}
    if has(ai){
      let nodes=if has(body){body.at("children",default:(body,))}else{()}
      let i=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology"))
      let stop=if i==none{nodes.len()}else{let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{i+1+n}}
      let extra()={if i==none{heading[Methods]};heading(level:2)[AI disclosure];ai}
      for (j,n) in nodes.enumerate(){if j==stop{extra()};n}
      if stop==nodes.len(){extra()}
    }else{body}
    s("figures");s("tables")
  }
  if mode in ("figures","tables","legends"){
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture({s("abstract");main-text();if not (swiss or dez){appendix()}},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");if not (swiss or dez) or mode=="figures"{section("Figure legends","figure-legends")}}
  }
  else if mode=="cover"{title(t:[Cover letter]);if named{identity();s("cover-letter")}}
  else if mode=="supplement"{title(t:[Supporting information]);if swiss or dez{appendix()};s("supplement");if zse or swiss or dez{section("Supplementary material legend","supplement-description")};refs()}
  else{
    title()
    if has(g("running_title")){block(width:100%,align(center,[(#g("running_title"))]))}
    if named{identity()}
    if (swiss or dez) and mode=="manuscript"{capture({abstract();main-text()})}
    else{abstract();if mode=="manuscript"{capture(main-text(),tables:alpine)}else{main-text()}}
    declarations()
    if (swiss or dez) and mode=="manuscript"{if present("appendix"){notice("Appendix is supplied as a separate supplementary file.","附录作为补充材料另交。","附錄作為補充資料另交。")}}
    else if mode=="manuscript"{capture(appendix(),tables:alpine)}else{appendix()}
    refs()
    if mode=="manuscript"{if alpine{deferred(table)};deferred(image)}
    {set par(leading:1.8pt,spacing:13.8pt) if neo;if not (swiss or dez) or mode!="manuscript"{section("Figure legends","figure-legends")}}
    section("Supplementary material","supplement-description")
    if (swiss or dez) and named and present("cover-letter"){
      if mode=="review-copy"{pagebreak(weak:true);section("Cover letter","cover-letter")}
      else{notice("Cover letter is submitted separately.","投稿信另交。","投稿信另交。")}
    }
    if present("supplement"){
      if mode=="review-copy"{section("Supporting information","supplement")}
      else{notice(local("Supporting information is submitted separately.","Ergänzendes Material wird separat eingereicht.","Le matériel supplémentaire est soumis séparément.","Il materiale supplementare è inviato separatamente."),"补充材料另行提交。","補充資料另行提交。")}
    }
  }
}
