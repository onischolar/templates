#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let placement="separate-all"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<crisis-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<crisis-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let start=here()
    counter("crisis-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("crisis-table-symbol").step()
        context{
          let n=counter("crisis-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<crisis-table-symbol-note>]
        }
      }
      body
    }
    context for m in query(selector(<crisis-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident(title-page:false)=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let affiliations=authors.map(units).flatten().dedup()
    for a in authors{
      block({set text(size:if title-page{14pt}else{12pt});[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(v=>v==u)+1)).join(","))}]})
    }
    for (i,u) in affiliations.enumerate(){block([#super(str(i+1))#u])}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()=if named{
    for a in authors{
      if a.at("corresponding",default:false){heading(numbering:none)[Correspondence];block(a.name);for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(v){block(v)}}}
      for (label,v) in (("Present address",a.at("present_address",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#a.name — #label: #v])}}
    }
    if has(s("contact-details")){s("contact-details");parbreak()}
    section("acknowledgements",[Acknowledgments])
    heading(numbering:none)[Conflict of Interest]
    if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[None.]}
    if has(s("ethics")) or has(s("consent")) or has(s("ai-declaration")){
      heading(numbering:none)[Publication Ethics];s("ethics");s("consent");s("ai-declaration")
    }
    section("author-contributions",[Authorship])
    if has(s("transparency")) or has(s("data-availability")) or has(s("preregistration")){
      heading(numbering:none)[Open Science];s("transparency");s("data-availability");s("preregistration")
    }
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[None.]}
  }
  let abstract()={
    let parts=(("abstract-background","Background"),("abstract-aims","Aims"),("abstract-methods","Method"),("abstract-results","Results"),("abstract-limitations","Limitations"),("abstract-conclusion","Conclusion"))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{if has(s(k)){block(width:100%,[*#label:* #s(k)]);parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0 or first-new-page{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    s("figures");s("tables")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<crisis-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<crisis-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<crisis-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<crisis-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          if x.n!=none{block(width:100%,sticky:true,strong([Table #x.n]))};if has(x.caption){block(width:100%,below:4pt,sticky:true,emph(x.caption))}
          align(left,table-body(x.body))
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{{set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:x.alt);oni-figure(x.body,kind:image,caption:x.caption)}}
      }else if kind==image and x.caption!=none{block(width:100%,sticky:true,strong([Figure#if x.n!=none{[ #x.n]}]));block(width:100%,below:lead,emph(x.caption))}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{
    set page(paper:"a4",margin:(top:25mm,bottom:20mm,x:25mm),numbering:none)
    set text(font:("Calibri","Carlito")+latin-sans,size:12pt)
    set par(leading:9pt,spacing:9pt,first-line-indent:0pt)
    show heading:set align(left)
    block(g("article_type"))
    if has(meta.title){block(width:100%,below:8pt,text(size:28pt,meta.title))}
    if has(g("subtitle")){block(width:100%,below:8pt,text(size:18pt,g("subtitle")))}
    ident(title-page:true);abstract();declarations()
  }
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="biographies"{title(t:[Author Biographies]);if named{s("author-biographies")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("figures");s("tables");appendix(first-new-page:false)},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Electronic Supplementary Material]);title();set figure(numbering:n=>"E"+str(n));s("supplement");section("supplement-legends",[Electronic Supplementary Material]);refs()}
  else{
    title();if has(g("subtitle")){title(t:g("subtitle"))};ident();abstract()
    if mode=="complete"{collect(main-content(),move:false)}else{collect(main-content(),tables:true,move:true)}
    for (k,label) in (("transparency","Research Transparency Statement"),("preregistration","Preregistration Statement"),("data-availability","Open Data and Materials"),("ethics","Publication Ethics"),("consent","Informed Consent"),("ai-declaration","Declaration of Use of Generative AI")){section(safe(k),label)}
    section("supplement-legends",[Electronic Supplementary Material])
    if mode!="complete" and has(s("supplement")){block([Electronic Supplementary Material is supplied separately.])}
    refs()
    if mode=="complete"{appendix();section("supplement",[Electronic Supplementary Material]);if named{pagebreak(weak:true);heading(numbering:none)[Title Page Author Notes];declarations();section("author-biographies",[Author Biographies]);section("cover-letter",[Cover letter])}}
    else{collect(appendix(),tables:true,move:true)}
    section("figure-legends",[Additional figure legends])
  }
}
