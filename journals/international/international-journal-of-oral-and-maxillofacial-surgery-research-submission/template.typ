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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+right)
  set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},number-align:left,numbering-scope:"document",number-clearance:10pt)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level==2{emph(h.body)}else if h.level==3{underline(text(weight:"regular",h.body))}else{text(weight:"regular",style:"italic",h.body)}]))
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
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[none declared]}
  let f=if named{s("funding")}else{s("funding-blind")}
  let fund=if has(f){f}else if g("funding_status")=="none"{[No funding.]}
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
  let destination(kind)=if kind==table{[here — see Tables after References.]}else{[here — see Figure captions and the separate figure file.]}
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
  let replay(kind,legend:false,without-cap:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if kind==table and i>0 and not legend{pagebreak(weak:true)}
      if kind==image and mode=="figures" and i>0 and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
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
      else{if not legend{align(center,p.body)};if not without-cap{cap}}
      if not without-cap and p.translated!=none{block(p.translated)}
      if not without-cap and kind!=table and p.note!=none{block(p.note)}
      if not without-cap{p.footnotes}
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
        pair([Email],a.at("email",default:""))
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      pair([Qualifications and positions],g("author_degrees"))
      pair([Institution address],g("institution_address"))
      pair([Corresponding author],authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.name).join(", "))
      pair([Postal address],g("correspondence_address"))
      pair([Email],g("correspondence_email"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      field([Additional author contacts],s("author-contacts"))
      pair([Sources of support],fund)
    }
    
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let abstract-page()={
    let keys=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion")
    if has(s("abstract")) or keys.any(k=>has(s(k))){
      heading(numbering:none,[Abstract])
      [#s("abstract") #s(keys.at(0)) #s(keys.at(1)) #s(keys.at(2)) #s(keys.at(3)) #s(keys.at(4))]
    }
    if has(g("trial_registration")){parbreak();[(#g("trial_registration"))]}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let heads=([Introduction],[Materials and Methods],[Results],[Discussion])
    let aliases=(([Introduction],[Background],),([Methods],[Materials and Methods],[Materials and methods],[Subjects and Methods],[Subjects and methods]),([Results],),([Discussion],))
    let keys=("introduction","methods","results","discussion")
    let eth=s(if named{"ethics"}else{"ethics-blind"})
    let cons=s(if named{"consent"}else{"consent-blind"})
    let method-start()=none
    let extra(i)=if i==3{s("limitations");parbreak();s("conclusion");parbreak()}else if i==1{field([Statistical analysis],s("statistical-analysis"),level:2)}
    let idx=aliases.map(a=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in a))
    let has-extra(i)=if i==1{has(s("statistical-analysis"))}else if i==3{has(s("limitations")) or has(s("conclusion"))}else{false}
    let emit(i)=if has(s(keys.at(i))) or has-extra(i){heading(numbering:none,heads.at(i));if i==1{method-start()};s(keys.at(i));parbreak();extra(i)}
    let done=()
    let active=none
    for (n,e) in nodes.enumerate(){
      if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
        if e.body in ([Conclusion],[Conclusions]){
          if active!=none{extra(active);active=none}
          if 3 not in done{emit(3);done.push(3);if not has(s("discussion")) and not has(s("conclusion")){heading(numbering:none,[Discussion])}}
          {show heading:none;e}
        }else{
        if active!=none{extra(active);active=none}
        if n in idx{
          let i=idx.position(v=>v==n)
          for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e;if i==1{method-start()};s(keys.at(i));parbreak()
          done.push(i);active=i
        }else{e}
        }
      }else{e}
    }
    if active!=none{extra(active)}
    for j in range(keys.len()){if j not in done{emit(j)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let meaningful=("body","introduction","methods","results","discussion").any(k=>has(s(k)))


  let declarations()={
    if named or has(fund) or has(conflict-value) or ("ethics","ethics-blind","consent","consent-blind","data-availability","data-availability-blind","ai-declaration","ai-declaration-blind","author-contributions").any(k=>has(s(k))){
      if has(s("acknowledgements")) or has(fund) or has(conflict-value) or ("ethics","ethics-blind","consent","consent-blind","data-availability","data-availability-blind","ai-declaration","ai-declaration-blind","author-contributions").any(k=>has(s(k))){pagebreak(weak:true)}
      if has(s("acknowledgements")) or has(fund) or has(conflict-value) or ("ethics","ethics-blind","consent","consent-blind","data-availability","data-availability-blind","ai-declaration","ai-declaration-blind","author-contributions").any(k=>has(s(k))){
        heading(numbering:none,[Acknowledgements])
        if named{s("acknowledgements");parbreak()}
        field([Funding],fund,level:2)
        field([Competing interests],conflict-value,level:2)
        field([Ethical approval],s(if named{"ethics"}else{"ethics-blind"}),level:2);field([Patient consent],s(if named{"consent"}else{"consent-blind"}),level:2)
        if named{field([Author contributions],s("author-contributions"),level:2)}
        field([Data availability],s(if named{"data-availability"}else{"data-availability-blind"}),level:2)
      }
    }
    field([Declaration of Generative AI and AI-assisted technologies in the writing process],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
  }
  let cover()=if named{heading(numbering:none,[Cover letter]);title();s("cover-letter");parbreak();for a in authors{a.name;parbreak()}}
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="bibliography"{title();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field([Figure legends],s("figure-legends"))}
  }
  else{
    title-page()
    if has(meta.title) and ("abstract","abstract-background","abstract-objective","body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    if ("abstract","abstract-background","abstract-objective","abstract-results").any(k=>has(s(k))){pagebreak(weak:true)}
    capture(combined())
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<art-item>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      replay(image,legend:true)
      s("figure-legends");parbreak()
      if mode=="complete"{pagebreak(weak:true);replay(image,without-cap:true)}
    }
    if mode=="complete"{if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplement()};if named{field([Cover letter],s("cover-letter"))}}
    else{
      if has(s("appendix")) or has(s("supplementary")){[Appendices and supporting information are submitted separately. Choose Supplementary material.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately. Choose Cover letter.];parbreak()}
    }
  }
}
