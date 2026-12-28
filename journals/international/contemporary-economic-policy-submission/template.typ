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
  let named=not meta.is_blind and mode in ("title","review-copy","cover","manuscript","manuscript-separated")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",n.pos().first())}else{[]})
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,underline(h.body))
  show heading.where(level:3):h=>[#underline(h.body). ]
  show heading.where(level:4):h=>[#underline(h.body). ]
  show heading.where(level:5):h=>[#underline(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context{if not query(<abstract-rejected-footnote>).any(m=>m.value==e.note.location()){e}}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let caption-top(label,title,translated:none)=block(width:100%,above:8pt,below:6pt,sticky:true,align(center,{
    if has(label){upper(label);parbreak()}
    if has(title){title}
    if has(translated){parbreak();translated}
  }))
  show:oni-figures.with(layout:p=>{
    caption-top(p.number,p.title,translated:p.translated)
    p.body
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(upper(t))))}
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
    for a in people{
      block(width:100%,sticky:true,[
        #strong(a.name)
        #if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if aff(a).len()>0{linebreak();aff(a).join("; ")}
        #if has(a.at("address",default:"")){linebreak();[Address: #a.address]}
        #if has(a.at("phone",default:"")){linebreak();[Phone: #a.phone]}
        #if has(a.at("email",default:"")){linebreak();[Email: #a.email]}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      ])
    }
  }
  let keywords()={
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
  }
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Data availability statement","data-availability")
    section("Conflict of interest","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Author contributions","author-contributions")
    section("Permissions","permitted-material")
    section("AI use declaration","ai-declaration")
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — export Separate tables.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — select Separate artwork to export the original image.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — export Separate tables.\]]))}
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
      let caption=caption-top(if r.n==none{none}else{[#r.supplement #r.n]},r.title,translated:r.translated)
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let abstract-block()=if present("abstract"){
    heading(numbering:none)[Abstract]
    if mode=="review-copy"{s("abstract")}
    else{
      let no-diagram=notice("Not accepted in the abstract — move this figure or table to the main text.","摘要不允许图表，请移至正文。","摘要不允許圖表，請移至正文。")
      show figure:f=>pdf.artifact(no-diagram)
      show table:t=>pdf.artifact(no-diagram)
      show math.equation:set math.equation(alt:"Equation not accepted in the abstract")
      show math.equation:e=>pdf.artifact(notice("Not accepted in the abstract — move this equation to the main text.","摘要不允许公式，请移至正文。","摘要不允許公式，請移至正文。"))
      show footnote:f=>context{
        pdf.artifact([#metadata(f.location())<abstract-rejected-footnote>])
        notice("Not accepted in the abstract — move this footnote to the main text.","摘要不允许脚注，请移至正文。","摘要不允許腳註，請移至正文。")
      }
      s("abstract")
    }
  }
  let title-fields()={
    title()
    identity()
    keywords()
    declarations()
    section("Abbreviations (alphabetical order)","abbreviations")
  }
  let main-text()={oni-run-in-headings(s("body"),levels:(3,4,5));s("tables");s("figures")}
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
    abstract-block()
    if mode!="review-copy"{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(footnote).update(0)
    }
    if has(g("jel_codes")){block([(#g("jel_codes"))])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if mode=="manuscript-separated"{
      capture(main-text(),tables:true)
    }else{main-text()}
    if named{declarations()}
    refs()
    if mode=="manuscript-separated"{deferred(image)}
    section("Figure legends","figure-legends")
    if mode=="review-copy"{
      appendix()
      section("Supplementary material","supplement")
      section("Abbreviations","abbreviations")
    }else{
      if present("appendix"){notice("Appendices are submitted as supporting information — choose Separate supporting information to export them.","附录另交，请选择独立补充材料导出。","附錄另交，請選擇獨立補充資料匯出。")}
      if present("supplement"){notice("Supplementary material is submitted separately — choose Separate supporting information.","补充材料另交，请选择独立补充材料导出。","補充資料另交，請選擇獨立補充資料匯出。")}
    }
  }
}
