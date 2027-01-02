#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"research")
  let original=kind in ("research","forefront","communication")
  set document(title:meta.title,author:authors.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:5.5pt,spacing:5.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set par(first-line-indent:0pt)
  let table-body(body)=context{
    let start=here()
    counter("abc-table-note").update(0)
    {
      show footnote:f=>{
        counter("abc-table-note").step()
        context{
          let mark=numbering("a",counter("abc-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<abc-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(selector(<abc-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  set footnote(numbering:n=>{
    let count=query(selector(<abc-table-note>).before(here())).len()
    numbering("1",calc.max(1,n - count))
  })
  show footnote.entry:f=>context{if not query(<abc-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    let contents={
      if p.above{captions;v(6pt,weak:true)}
      p.body
      if not p.above{v(6pt,weak:true);captions}
      if p.note!=none{block(p.note)}
    }
    if p.kind==table{table-body(contents)}else{contents;p.footnotes}
  })
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){
      block(width:100%,text(style:"italic",(research:[Research Paper],forefront:[Paper in Forefront],communication:[Communication],review:[Critical Review],trends:[Trends],letter:[Letter to the Editor]).at(kind,default:[Research Paper])))
      block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))
    }
    if has(g("title_note")) and named{block(g("title_note"))}
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      if authors.len()>0{
        block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}#if a in contacts{super("*")}]).join(", "))
        for (i,u) in all.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in authors{
          let details=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
          if details.len()>0{block(width:100%,[#if a in contacts{[Corresponding author: ]}#a.name: #details.join("; ")])}
          if has(a.at("note",default:"")){block([#a.name: #a.note])}
          if has(a.at("present_address",default:"")){block([#a.name, Present address: #a.present_address])}
        }
      }
      section([Contact details],s("contact-details"))
    }
  }
  let abstract()={
    section([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let graphical()={
    show figure:set figure(numbering:none)
    s("graphical-abstract")
  }
  let cover()=if named{
    section([Cover letter],s("cover-letter"))
    section([Significance],s("cover-significance"))
    section([Novelty],s("cover-novelty"))
    section([Contribution],s("cover-contribution"))
    section([Suggested reviewers],s("reviewer-suggestions"))
  }
  let has-cover=("cover-letter","cover-significance","cover-novelty","cover-contribution","reviewer-suggestions").any(k=>has(s(k)))
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:5.5pt,entry-spacing:5.5pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    if cuts.len()==0{heading[Appendix]}
    oni-run-in-headings(a,levels:(4,5,6))
  }
  let content()={s("body");s("tables");s("figures");appendix()}
  let capture-art(c)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let x=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{(body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes)}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,..x))<abc-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<abc-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,translated:none,note:none,footnotes:[]))<abc-art>])
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    show footnote:f=>none
    pdf.artifact(c)
  }
  let export-art(kind,legends:false)=context{
    let items=query(<abc-art>).map(m=>m.value).filter(v=>v.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table or legends{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[#x.supplement #x.n] #x.title])}}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind==table or legends{if has(x.translated){block(x.translated)};if has(x.note){block(x.note)};x.footnotes}
    }
    if legends{s("figure-legends")}
  }
  let supplement()={section([Supplementary material],s("supplementary"));section([Supplementary captions],s("supplementary-caption"))}
  if mode=="title"{title();return}
  if mode=="cover"{cover();return}
  if mode=="graphical-abstract"{graphical();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture-art(content())
    export-art(if mode=="tables"{table}else{image},legends:mode=="legends")
    return
  }
  title()
  abstract()
  let bod=s("body")
  let nodes=if has(bod){bod.at("children",default:(bod,))}else{()}
  let method=nodes.position(n=>n.func()==heading and n.at("depth",default:1)==1 and lower(number-text(n.body)) in ("methods","materials and methods","methods and materials","methods & materials","methodology","material and methods"))
  let ai()=if has(safe("ai-declaration")){heading(level:2,numbering:none,outlined:false)[Declaration of generative AI use];safe("ai-declaration");parbreak()}
  if method!=none{
    let next=nodes.slice(method+1).position(n=>n.func()==heading and n.at("depth",default:1)==1)
    let stop=if next==none{nodes.len()}else{method+1+next}
    oni-run-in-headings(nodes.slice(0,stop).join(),levels:(4,5,6))
    ai()
    oni-run-in-headings(nodes.slice(stop).join(),levels:(4,5,6))
  }else{oni-run-in-headings(bod,levels:(4,5,6));ai()}
  s("tables");s("figures");appendix()
  if named{section([Acknowledgments],s("acknowledgements"))}
  section([Figure legends],s("figure-legends"))
  if has(bod) or ("funding","competing-interests","ethics-statement","consent","data-availability","author-contributions").any(k=>has(safe(k))){
    heading(numbering:none,outlined:false)[Statements and Declarations]
    for (k,l) in (("funding",[Funding]),("competing-interests",[Competing interests]),("ethics-statement",[Ethics approval]),("consent",[Consent]),("data-availability",[Data availability]),("author-contributions",[Author contributions])){
      if has(safe(k)) or (k=="competing-interests" and has(bod)) or (original and k=="data-availability" and has(bod)){heading(level:2,numbering:none,outlined:false,l);safe(k);parbreak()}
    }
  }
  references()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,outlined:false)[Graphical abstract];graphical()}
    if named and has-cover{pagebreak(weak:true);cover()}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block[Supplementary material is supplied separately.]}
    if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
    if named and has-cover{block[The cover letter is supplied separately.]}
  }
}
