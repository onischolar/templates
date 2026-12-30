#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set text(weight:"bold")
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:(x:none,y:.45pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let manual-refs()=if present("bib_manual"){
    heading(numbering:none)[Unassigned references]
    [The journal requires source citations in the endnotes rather than a separate reference list.]
    parbreak()
    s("bib_manual")
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,[#strong(a.name)#if units.len()>0{[: #units.join("; ")]}])
      if a.at("corresponding",default:false){block([Correspondence to be sent to: #a.name])}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("present_address",default:"")){if has(v){block(v)}}
    }
    section("Contact details","contact-details")
  }
  let cover()={
    title(t:[Cover letter]);title();identity()
    if named{
      s("cover-letter")
      section("Competing interests","conflicts")
      section("Funding","funding")
      section("Acknowledgments","acknowledgements")
      section("AI disclosure","ai-declaration")
    }
  }
  let appendix(material)=if has(material){
    let p=material.at("children",default:(material,))
    let cuts=range(p.len()).filter(i=>p.at(i).func()==heading and p.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:p.len())}else{p.len()}
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        p.slice(start,end).join()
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
  let capture(body, source-only:false, tables:false, images:true,inline:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<cmr-art>])
        if inline{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n about here — submitted separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here.]))}
        }
      }else if not source-only{f}
    }
    if (tables and not inline) or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<cmr-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Table about here — submitted separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show link:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<cmr-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false,captions-only:false)=context{
    let rows=query(<cmr-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if rows.len()>0 and not artwork and (kind==image or captions-only) {
      if mode!="legends"{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Table captions]}else{[Figure captions]})
    }
    for (i,r) in rows.enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:15.6pt,below:15.6pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if not captions-only{counter(footnote).update(0);r.body}}else if artwork{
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
  let note-counter=counter("cmr-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<cmr-note>).any(x=>x.value.origin==e.note.location()) and not query(<cmr-source-footnote>).any(x=>x.value==e.note.location()){e}}
  let body-notes(x)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<cmr-note>#link(label("cmr-note-"+str(i)),super(str(i)))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<cmr-note>).map(x=>x.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Endnotes]
      for r in rows{block(width:100%,[#metadata(none)#label("cmr-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  let all-art()={s("body");s("figures");s("tables");appendix(s("appendix"))}
  let artwork(k)={
    title(t:if k==image{[Figures]}else{[Tables]})
    capture(all-art(),source-only:true,tables:true,images:true)
    deferred(k,artwork:true)
    if k==image{s("figure-legends")}
  }
  if mode=="title"{title();identity()}
  else if mode=="cover"{cover()}
  else if mode=="figures"{artwork(image)}
  else if mode=="tables"{artwork(table)}
  else if mode=="supplement"{
    title(t:[Supporting material]);title();identity()
    body-notes(s("supplement"));notes();manual-refs()
  }
  else{
    title()
    if named{identity()}
    body-notes({
      section("Abstract","abstract")
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
      section("Key Recommendations","key-recommendations")
      if mode=="complete"{all-art()}else{capture(all-art(),tables:true,images:true)}
      if named {section("Acknowledgments","acknowledgements");section("Funding","funding");section("Competing interests","conflicts")}
      if named{section("AI disclosure","ai-declaration")}else{section("AI disclosure","ai-declaration-blind")}
      if mode=="complete"{section("Supporting material","supplement")}
      else if present("supplement"){block([Supporting material is supplied separately.])}
    })
    notes()
    manual-refs()
    if mode=="complete"{
      section("Figure captions","figure-legends")
      if named and present("cover-letter"){pagebreak(weak:true);cover()}
    }else if present("figure-legends"){
      section("Figure captions","figure-legends")
    }
  }
}
