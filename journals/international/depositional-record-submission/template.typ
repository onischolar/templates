#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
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
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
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
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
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
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<tdr-art>])
        if inline{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n about here — submitted separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here.]))}
        }
      }else if not source-only{f}
    }
    if (tables and not inline) or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<tdr-art>]}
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
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<tdr-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false,captions-only:false)=context{
    let rows=query(<tdr-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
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
  show footnote.entry:e=>context{
    if not query(<tdr-source-footnote>).any(x=>x.value==e.note.location()){e}
  }
  let conflict(level:2)={
    let v=if named and present("conflicts"){s("conflicts")}else{s("conflicts-blind")}
    heading(level:level,numbering:none)[Conflict of interest]
    if has(v){v;parbreak()}else if g("conflict_status")=="none"{[The authors declare no conflict of interest.];parbreak()}
  }
  let acknowledgements()={
    heading(numbering:none)[Acknowledgements]
    if named{
      s("acknowledgements");parbreak()
      s("funding");parbreak()
    }
    conflict()
  }
  let data-note()={
    let v=if named and present("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    heading(numbering:none)[Data availability statement]
    if has(v){v;parbreak()}
  }
  let declarations()={
    if named{section("Author contributions","author-contributions")}
    acknowledgements()
    if named{section("AI disclosure","ai-declaration")}
    else{section("AI disclosure","ai-declaration-blind")}
  }
  let all-art()={s("body");s("figures");s("tables");appendix(s("appendix"))}
  let artwork(k,legend:false)={
    title(t:if legend{[Figure legends]}else if k==image{[Figures]}else{[Tables]})
    capture(all-art(),source-only:true,tables:true,images:true)
    deferred(k,artwork:not legend,captions-only:legend)
    if k==image{s("figure-legends")}
  }
  let supp-contents()={
    title(t:[Supporting information])
    title()
    identity()
    section("Data and files","supporting-information-list")
    context {
      let rows=query(selector(figure.where(kind:image)).or(figure.where(kind:table)).after(here()))
      let nested=query(selector(<tdr-captioned-table>).after(here())).map(m=>m.value)
      let bare=query(selector(<tdr-bare>).after(here())).filter(m=>m.value not in nested)
      if rows.len()>0 or bare.len()>0{
        heading(numbering:none)[Contents]
        for f in rows{
          let p=oni-parts(f)
          let n=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
          let name=if f.kind==image{[Figure]}else{[Table]}
          block(width:100%,[#link(f.location(),[#name #n#if p!=none and has(p.title){[: #p.title]}else if f.caption!=none{[: #f.caption.body]}])])
        }
        for x in bare{block(width:100%,link(x.location(),[Uncaptioned table]))}
      }
    }
    if present("supplement"){
      pagebreak(weak:true)
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      show figure.where(kind:image):set figure(supplement:[Figure])
      show table:t=>context{pdf.artifact([#metadata(t.location())<tdr-bare>]);t}
      show figure.where(kind:table):f=>{show table:t=>context{pdf.artifact([#metadata(t.location())<tdr-captioned-table>]);t};f}
      s("supplement")
    }
  }
  if mode=="title"{title();identity()}
  else if mode=="cover"{
    title(t:[Cover letter]);title();identity()
    if named{s("cover-letter")}
    conflict(level:1)
  }
  else if mode=="figures"{artwork(image)}
  else if mode=="tables"{artwork(table)}
  else if mode=="legends"{artwork(image,legend:true)}
  else if mode=="supplement"{supp-contents();refs()}
  else{
    front()
    data-note()
    counter(heading).update(0)
    all-art()
    declarations()
    refs()
    section("Figure legends","figure-legends")
    if present("supplement") or present("supporting-information-list"){
      if mode=="review-copy"{pagebreak(weak:true);supp-contents()}
      else{notice("Supporting information is submitted separately.","补充资料另交。","補充資料另交。")}
    }
    if named and present("cover-letter") and mode=="review-copy"{
      pagebreak(weak:true);title(t:[Cover letter]);title();identity();s("cover-letter");conflict(level:1)
    }
  }
}
