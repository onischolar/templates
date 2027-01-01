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
  let venue="Physical Activity Review"
  let lead=1.65pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:10pt,below:5pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("par-table-note").update(0)
    {
      show footnote:f=>{
        counter("par-table-note").step()
        context{let mark=numbering("a",counter("par-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<par-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<par-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<par-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<par-source-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:10pt,text(size:14pt,weight:"bold",meta.title))}
  let safe(k)=if named{k}else{k+"-blind"}
  let identity()=if named{
    let corr=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("orcid",default:"")){details.push("ORCID: "+a.orcid)}
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if a in corr or (corr.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
    section("Author contributions","author-contributions")
  }
  let declarations()={
    if named{section("Acknowledgments","acknowledgements")}
    section("Funding",safe("funding"))
    section("Conflicts of interest",safe("conflicts"))
    section("Data availability",safe("data-availability"))
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:lead,entry-spacing:3pt,hanging-indent:.2in)}else{s("bib_manual")}
  }
  let abstract()={
    let parts=(([Background],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Material and Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusions],(s("abstract-conclusions"),s("abstract-discussion")).filter(has).join([ ])))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none)[Abstract]
      {set text(font:latin-serif,size:10pt)
      block(inset:(x:.25in),width:100%,{if present("abstract"){s("abstract");parbreak()};for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}})}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<par-art>])
      if not only{block([#f.supplement #if n!=none{n} appears in the manuscript's #if f.kind==table{[Tables]}else{[Figures]} section.])}
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<par-art>#if not only{block([Table appears in the manuscript's Tables section.])}])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<par-source-note>])};content}else{content}
  }
  let art(kind,display:true,main:false)=context{
    let xs=query(<par-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if xs.len()>0{
      if main{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Tables]}else if display{[Figures]}else{[Figure legends]})
      for (i,x) in xs.enumerate(){
        if display{
          if i>0{pagebreak(weak:true)}
          if kind==table{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[Table #x.n] #x.title])};body-table(x.body)}
          else{if x.n!=none{block([Figure #x.n])};align(center,x.body)}
        }else{if x.n!=none or has(x.title){block(width:100%,[#strong[Figure #x.n] #x.title])}}
        if kind==table or not display{
          if has(x.translated){block(x.translated)}
          if has(x.note){block(x.note)}
          if has(x.footnotes){x.footnotes}
        }
      }
    }
    if kind==image and not display{section("Additional figure legends","figure-legends")}
  }
  if mode=="title"{title();identity();declarations();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary captions","supplementary-caption");references();return}
  if mode in ("tables","figures"){
    title();collect({s("body");s("appendix");s("figures");s("tables")},only:true)
    art(if mode=="tables"{table}else{image},display:true);return
  }
  title();identity();abstract()
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let i=nodes.position(x=>x.func()==heading and {let h=lower(number-text(x.body));h.contains("method") or h.contains("protocol")})
  let additions()={for (l,k) in (("Statistical Analysis","statistical-methods"),("Ethics approval","ethics"),("Informed consent","consent"),("AI use declaration","ai-declaration")){
    let sk=if k=="statistical-methods"{k}else{safe(k)}
    if present(sk){if i==none{section(l,sk)}else{heading(level:calc.min(3,nodes.at(i).depth+1),numbering:none,l);s(sk);parbreak()}}
  }}
  let end=if i==none{nodes.len()}else{range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=nodes.at(i).at("depth",default:1))}
  oni-run-in-headings({for (n,v) in nodes.enumerate(){if end!=none and n==end{additions()};v};if end==none or end==nodes.len(){additions()}},levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:10pt,below:5pt,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  section("Notes","notes")
  declarations()
  references()
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
  if named and present("cover-letter") and mode=="complete"{section("Cover letter","cover-letter")}
}
