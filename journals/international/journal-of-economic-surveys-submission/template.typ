#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named=not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[
         #strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        #if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if aff(a).len()>0{linebreak();aff(a).join("; ")}
        #if has(a.at("email",default:"")){linebreak();[Email: #a.email]}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      ])
    }
    section("Present address","present-address")
  }
  let keywords()={
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
  }
  let declarations()={
    if present("acknowledgements") or present("funding"){
      heading(numbering:none)[Acknowledgments]
      if present("acknowledgements"){s("acknowledgements");parbreak()}
      if present("funding"){block([*Funding:* #s("funding")])}
    }
    section("Data availability statement","data-availability")
    section("Conflict of interest","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Author contributions","author-contributions")
    section("Permissions","permitted-material")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — the table follows References.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — select Separate artwork to export the original image.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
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
      if (kind==table and (mode!="tables" or i>0)) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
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
  let method-statements()={
    section("AI use disclosure","ai-declaration")
    section("Reporting guidelines statement","reporting-statement")
    if present("prisma-flow"){s("prisma-flow")}
  }
  let flow-body()={
    let body=s("body")
    if not present("ai-declaration") and not present("reporting-statement") and not present("prisma-flow"){body;return}
    let parts=if body!=none and body.has("children"){body.children}else{(body,)}
    let index=parts.position(v=>v!=none and v.func()==heading and {
      let t=lower(number-text(v.body))
      t.contains("method") or t.contains("methodology")
    })
    if index==none{
      body
      heading(numbering:none)[Methods]
      method-statements()
    }else{
      let level=parts.at(index).at("depth",default:parts.at(index).at("level",default:1))
      let end=range(index+1,parts.len()).find(i=>parts.at(i)!=none and parts.at(i).func()==heading and parts.at(i).at("depth",default:parts.at(i).at("level",default:1))<=level)
      let cut=if end==none{parts.len()}else{end}
      parts.slice(0,cut).join()
      method-statements()
      parts.slice(cut).join()
    }
  }
  let title-fields()={
    title()
    identity()
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    if has(g("article_type")){block([*Article type:* #(("survey":"Survey article","meta-analysis":"Meta-analysis","systematic-review":"Systematic review","bibliometric":"Bibliometric study").at(g("article_type"),default:g("article_type")))])}
    declarations()
  }
  let main-text()={flow-body();s("tables");s("figures")}
  if mode=="title"{title-fields()}
  else if mode=="cover"{title(t:[Cover letter]);title();identity();s("cover-letter")}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Figure legends","figure-legends")}
  }
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    appendix()
    section("Supplementary material","supplement")
    refs()
  }
  else{
    title()
    if named{identity()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if mode=="review-copy"{main-text()}
    else{capture(main-text(),tables:true)}
    if named{declarations();if has(g("short_title")){block([*Running title:* #g("short_title")])}}
    refs()
    if mode!="review-copy"{deferred(table);deferred(image)}
    section("Figure legends","figure-legends")
    if mode=="review-copy"{appendix();section("Supplementary material","supplement")}
    else{
      if present("appendix"){notice("Appendices are submitted as supporting information — choose Separate supporting information to export them.","附录另交，请选择独立补充材料导出。","附錄另交，請選擇獨立補充資料匯出。")}
      if present("supplement"){notice("Supplementary material is submitted separately — choose Separate supporting information.","补充材料另交，请选择独立补充材料导出。","補充資料另交，請選擇獨立補充資料匯出。")}
    }
  }
}
