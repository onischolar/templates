#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","supplement","review-copy")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.3in,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:17pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  let caption-text(c)=if c.func()==text{text(c.text.trim(regex("[.!?;:]+$"),at:end))}else if c.has("children") and c.children.len()>0{c.children.slice(0,-1).join()+caption-text(c.children.last())}else{c}
  show figure.caption.where(kind:image):c=>context block(width:100%,sticky:true,{
    if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);[ ]}
    caption-text(c.body)
  })
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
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
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix(material,online:false)={
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let label-text=if online{[Online Appendix #letter]}else{[Appendix #letter]}
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:17pt,below:8.7pt,sticky:true,strong([#label-text#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[: #units.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("address",default:""),a.at("present_address",default:"")){if has(v){[; #v]}}])
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let front()={
    title()
    identity()
    section("Key points","key-points")
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let conflict()={
    let v=if named and present("conflicts"){s("conflicts")}else{s("conflicts-blind")}
    heading(numbering:none)[Declaration of competing interests]
    if has(v){v;parbreak()}else if g("conflict_status")=="none"{[Declarations of interest: none.];parbreak()}
  }
  let data-note()={
    let v=if named and present("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    if has(v){heading(numbering:none)[Data availability];v;parbreak()}
  }
  let private()=if named{
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("CRediT authorship contribution statement","author-contributions")
  }
  let declarations()={
    if named{section("Ethical approval","ethics");section("Informed consent","consent-participate")}
    else{section("Ethical approval","ethics-blind");section("Informed consent","consent-participate-blind")}
    data-note()
    conflict()
    if named{section("Declaration of generative AI and AI-assisted technologies in the writing process","ai-declaration")}
    else{section("Declaration of generative AI and AI-assisted technologies in the writing process","ai-declaration-blind")}
  }
  if mode=="title"{
    title();identity();private();if named{declarations()}
  }
  else if mode=="supplement"{
    title(t:[Supplementary information]);title();identity()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    {
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supplement")
    }
    refs()
  }
  else{
    front()
    counter(heading).update(0)
    s("body");s("figures");s("tables")
    appendix(s("appendix"))
    private()
    declarations()
    refs()
    if present("supplement"){
      if mode=="review-copy"{
        pagebreak(weak:true)
        heading(numbering:none)[Supplementary information]
        for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:"S1")
        set math.equation(numbering:"(S1)")
        s("supplement")
      }else{notice("Supporting information is submitted separately.","补充资料另交。","補充資料另交。")}
    }
  }
}
