#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue="Journal of Healthcare Management"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("jhm-table-note").update(0)
    {
      show footnote:f=>{
        counter("jhm-table-note").step()
        context{let mark=numbering("a",counter("jhm-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jhm-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<jhm-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  let nc=counter("jhm-endnote")
  show footnote.entry:e=>context{if not query(<jhm-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jhm-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<jhm-source-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let notes=query(<jhm-endnote>).map(m=>m.value)
    if notes.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for n in notes{block(width:100%,[#metadata(none)#label("jhm-endnote-"+str(n.index))#super(str(n.index)) #n.body])}
      s("notes")
    }
  }
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,align(center,strong(meta.title)))}
  let safe(k)=if named{k}else{k+"-blind"}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("degree","credentials","department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    if has(meta.at("author_degrees",default:"")){block([Postgraduate degrees and credentials: #meta.author_degrees])}
    if has(meta.at("short_title",default:"")){block([Short title: #meta.short_title])}
    section("Acknowledgments","acknowledgements")
    section("AI use declaration","ai-declaration")
    section("Contact details","contact-details")
    heading(numbering:none)[Conflicts of Interest and Source of Funding]
    if present("conflicts"){s("conflicts")}else if meta.at("no_conflict",default:false){[None declared.]}
    if present("funding"){parbreak();s("funding")}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:0pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let summary()={
    let parts=(([Goal],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Methods],s("abstract-methods")),([Principal Findings],s("abstract-results")),([Practical Applications],(s("abstract-conclusions"),s("abstract-discussion"),s("practical-applications")).filter(has).join([ ])))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none)[Summary]
      if present("abstract"){s("abstract");parbreak()}
      for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jhm-art>])
      
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jhm-art>])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<jhm-source-note>])};content}else{content}
  }
  let art(kind:none,new-page:true)=context{
    let xs=query(<jhm-art>).map(m=>m.value).filter(x=>kind==none or x.kind==kind)
    for (i,x) in xs.enumerate(){
      if new-page or i>0{pagebreak(weak:true)}
      if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[ #if x.kind==table{[Table]}else{[Figure]} #x.n ]]);if has(x.title){block(width:100%,sticky:true,emph(x.title))}}
      if x.kind==table{body-table(x.body)}else{align(center,x.body)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  if mode=="title"{title();identity();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();heading(numbering:none)[Supplemental Digital Content];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplemental captions","supplementary-caption");references();return}
  if mode in ("tables","figures"){title();collect({s("body");s("appendix");s("figures");s("tables")},only:true);art(kind:if mode=="tables"{table}else{image},new-page:false);return}
  if named and (people.len()>0 or ("acknowledgements","ai-declaration","conflicts","funding","contact-details").any(present) or has(meta.at("author_degrees",default:"")) or has(meta.at("short_title",default:"")) or meta.at("no_conflict",default:false)){title();identity();pagebreak(weak:true)}
  title();summary()
  collect({
    show footnote:f=>context{nc.step();context{let n=nc.get().first();[#metadata((index:n,body:f.body,origin:f.location()))<jhm-endnote>#link(label("jhm-endnote-"+str(n)),super(str(n)))]}}
    {set par(first-line-indent:(amount:.5in,all:true));oni-run-in-headings(s("body"),levels:(4,5))}
    s("figures");s("tables")
    if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  })
  endnotes()
  if not named{section("AI use declaration","ai-declaration-blind");section("Conflicts of interest","conflicts-blind");section("Funding","funding-blind")}
  section("Ethics approval",safe("ethics"));section("Data availability",safe("data-availability"));section("Consent",safe("consent"))
  references()
  art()
  section("Supplemental Digital Content list","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplemental Digital Content","supplement")}else{block([Supplemental Digital Content is supplied separately.])}}
  if named and mode=="complete"{section("Cover letter","cover-letter")}
}
