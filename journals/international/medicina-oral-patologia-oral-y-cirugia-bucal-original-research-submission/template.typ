#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=11pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level==2{emph(h.body)}else if h.level==3{text(weight:"regular",style:"italic",h.body)}else{text(weight:"regular",h.body)}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:12pt)
  let note-mark(n)=numbering("a",n)
  show table.cell:set footnote(numbering:note-mark)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[None.]}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-value=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{[here — see the separate Tables file.]}else{[here — see the separate Figures file.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #n #destination(f.kind)]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(width:100%,above:6pt,align(left,[#[Unnumbered table] #destination(table)]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode in ("tables","figures") and i>0 and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n:* #p.title])}
      if kind==table{
        cap
        if not legend{
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=note-mark(counter("local-table-notes").get().first())
                [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<local-table-note>]}
            };p.body}
            if p.note!=none{block(p.note)}
            context for item in query(<local-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
          }
        }
      }
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplement()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #[Appendix] #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#[Appendix]]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A.1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    field([Supplementary material],s("supplementary"))
  }

  let title-page()={
    title()
    pair([Running title],g("running_title"))

    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("orcid",default:"")){[ — ORCID: #a.at("orcid")]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],g("correspondence_address"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      pair([Academic degrees and positions],g("author_degrees"))
      field([Additional author contacts],s("author-contacts"))
    }
  }
  let abstract-page()={
    let keys=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion")
    if has(s("abstract")) or keys.any(k=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s(keys.at(0))) or has(s(keys.at(1))){pair(if g("journal")=="jced"{[Objectives]}else{[Background]},[#s(keys.at(0)) #s(keys.at(1))])}
      pair([Materials and methods],s(keys.at(2)))

      pair([Results],s(keys.at(3)))
      pair([Conclusions],s(keys.at(4)))
    }
    pair([Keywords],meta.keywords_list.join("; "))
    pair([Running title],g("running_title"))

  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let heads=([Introduction],[Materials and Methods],[Results],[Discussion],[Conclusions])
    let aliases=(([Introduction],),([Methods],[Materials and Methods],[Materials and methods],[Material and methods]),([Results],),([Discussion],),([Conclusion],[Conclusions]))
    let keys=("introduction","methods","results","discussion","conclusion")
    let extra(i)=if i==1{
      field([Informed consent],s(if named{"consent"}else{"consent-blind"}),level:2)

    }else if i==3{s("limitations");parbreak()}
    let idx=aliases.map(a=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in a))
    let has-extra(i)=if i==1{has(s(if named{"consent"}else{"consent-blind"}))}else if i==3{has(s("limitations"))}else{false}
    let emit(i)=if has(s(keys.at(i))) or has-extra(i){heading(numbering:none,heads.at(i));s(keys.at(i));parbreak();extra(i)}
    let done=()
    let active=none
    for (n,e) in nodes.enumerate(){
      if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
        if active!=none{extra(active);active=none}
        if n in idx{
          let i=idx.position(v=>v==n)
          for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e;s(keys.at(i));parbreak()
          done.push(i);active=i
        }else{e}
      }else{e}
    }
    if active!=none{extra(active)}
    for j in range(keys.len()){if j not in done{emit(j)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let meaningful=("body","introduction","methods","results","discussion","conclusion").any(k=>has(s(k)))
  let declarations()={

    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Data availability statement],s(if named{"data-availability"}else{"data-availability-blind"}))
    field([Declaration of AI use],ai-value)
    if meaningful or has(conflict-value){heading(numbering:none,[Conflicts of interest]);if has(conflict-value){conflict-value;parbreak()}}
    if meaningful or has(s(if named{"ethics"}else{"ethics-blind"})){heading(numbering:none,[Ethics]);s(if named{"ethics"}else{"ethics-blind"});parbreak()}
    if named{
      if meaningful or has(fund){heading(numbering:none,[Source of Funding]);if has(fund){fund;parbreak()}}
      if meaningful or has(s("author-contributions")){heading(numbering:none,[Authors’ contributions]);s("author-contributions");parbreak()}
    }

  }
  let cover()=if named{
    heading(numbering:none,[Cover letter])
    title()
    s("cover-letter");parbreak()
    for a in authors{a.name;parbreak()}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode in ("figures","legends"){field([Figure captions],s("figure-legends"))}
  }

  else if mode=="details"{
    heading(numbering:none,if g("journal")=="jced"{[Journal of Clinical and Experimental Dentistry — submission Details]}else{[Medicina Oral Patología Oral y Cirugía Bucal — submission Details]})
    pair([Article type],[Original article])
    pair([Section],g("section"))
    title-page()
    abstract-page()
    declarations()
    refs()
    if named{cover()}
  }
  else{
    if mode=="complete"{
      if named and (authors.len()>0 or has(g("running_title")) or has(g("author_degrees"))){title-page();pagebreak(weak:true)}
      if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){abstract-page();pagebreak(weak:true)}
      else if meta.keywords_list.len()>0{abstract-page();pagebreak(weak:true)}
    }else if meaningful{
      if has(meta.title) or has(s("abstract")) or meta.keywords_list.len()>0 or has(g("running_title")){[Title, abstract, keywords and editorial declarations are supplied in the separate Submission Details export.];parbreak()}
    }
    if not meaningful and not has(s("bibliography")) and not has(s("bib_manual")){title()}
    capture(combined())
    refs()
    if mode=="complete"{declarations();replay(table);replay(image);field([Figure captions],s("figure-legends"));supplement();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary").any(k=>has(s(k))){[Appendices are supplied separately. Choose Supplementary material.];parbreak()}
      if has(s("figure-legends")){[Figure captions are supplied in the Figures export.];parbreak()}
    }
  }
}
