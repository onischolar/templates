#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","review-copy","title","cover","supplement")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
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
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let value=c.at("alt",default:none)
      return (if value==panel-caption{none}else{value},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=number-text(blocks.first().body).replace(regex("^\([a-z]\)\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{number-text(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([#strong[Alt text:] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block([#strong[Alt text:] Add a description of this image for accessibility.])}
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
  show figure.where(kind:image): f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[: #units.join("; ")]}#for v in (a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:""),a.at("present_address",default:"")){if has(v){[; #v]}}])
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let ai-text()={
    let v=if named and present("ai-declaration"){s("ai-declaration")}else{s("ai-declaration-blind")}
    if has(v){v}
    else if g("ai_status")=="none"{[No generative AI was used in preparing this manuscript.]}
    else{[]}
  }
  let note-counter=counter("icc-endnote")
  set footnote.entry(separator:none) if mode in ("manuscript","review-copy","title","cover","supplement")
  show footnote.entry:e=>context{if not query(<icc-note>).any(x=>x.value.origin==e.note.location()){e}}
  let body-notes(x)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<icc-note>#link(label("icc-note-"+str(i)),super(str(i)))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<icc-note>).map(x=>x.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for r in rows{block(width:100%,[#metadata(none)#label("icc-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  if mode=="title"{title();identity()}
  else if mode=="cover"{
    title(t:[Cover letter]);title();identity()
    if named{s("cover-letter")}
    heading(numbering:none)[AI disclosure]
    ai-text()
  }
  else if mode=="supplement"{
    title(t:[Supporting information])
    title()
    identity()
    body-notes({s("supplement");s("reproducibility-note")})
    notes()
    refs()
  }
  else{
    if named and (people.len()>0 or present("contact-details") or present("author-note")){
      title();identity();pagebreak(weak:true)
    }
    body-notes(title(t:[#meta.title#footnote([AI disclosure: #ai-text()])]))
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([*JEL classifications:* #g("jel_codes")])}
    counter(heading).update(0)
    body-notes({s("body");s("figures");s("tables");appendix()})
    if named{
      section("Author contributions","author-contributions")
      section("Ethics approval","ethics")
      section("Data and code availability","data-availability")
      section("Conflict of interest","conflicts")
      section("Funding","funding")
      section("Acknowledgements","acknowledgements")
    }else{
      section("Data and code availability","data-availability-blind")
      section("Ethics approval","ethics-blind")
      section("Conflict of interest","conflicts-blind")
    }
    if present("supplement") or present("reproducibility-note"){
      if mode=="review-copy"{body-notes({section("Supporting information","supplement");section("Reproducibility package note","reproducibility-note")})}
      else{notice("Supporting materials are submitted separately.","补充资料另交。","補充資料另交。")}
    }
    if named and present("cover-letter"){
      if mode=="review-copy"{section("Cover letter","cover-letter")}
      else{notice("The cover letter is submitted separately.","投稿信另交。","投稿信另交。")}
    }
    notes()
    refs()
  }
}
