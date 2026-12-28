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
  let lead=8.7pt
  let en=true
  let l(es,english)=if en{english}else{es}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:20.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:20.7pt+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:20.7pt+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level>=3{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:10pt)
  show table.cell:set text(weight:"regular")
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([Ninguno.],[None.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([Sin financiación.],[No funding.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([Bibliografía],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-value=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=[here — see separate illustrations.]
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #n #destination(f.kind)]))}
    }
    show figure.where(kind:table):f=>if source-only{none}else{f}
    show table:t=>if not source-only{t}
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
      if (mode in ("tables","figures") and i>0 or kind in (table,image) and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{
        cap
        if not legend{
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=numbering("a",counter("local-table-notes").get().first())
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
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #l([Anexo],[Appendix]) #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:l([Anexo],[Appendix]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#l([Anexo],[Appendix])]}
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
    field(l([Material suplementario],[Supplementary material]),s("supplementary"))
  }

  let title-page()={
    title()

    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("orcid",default:"")){[ — ORCID: #a.at("orcid")]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair(l([Correspondencia],[Corresponding author]),a.name)
        pair(l([Correo electrónico],[Email]),a.at("email",default:""))
      }
      pair(l([Dirección postal],[Postal address]),g("correspondence_address"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Correo electrónico],[Email]),g("correspondence_email"))}

      field(l([Contactos adicionales],[Additional author contacts]),s("author-contacts"))
      field(l([Participación de cada persona autora],[Author contributions]),s("author-contributions"))
      field(l([Financiación],[Funding]),fund)
      field(l([Conflicto de intereses],[Competing interests]),conflict-value)
    }
  }
  let abstract-group()={
    let english=true
    let prefix="abstract"
    let keys=("-background","-objective","-methods","-results","-conclusion").map(k=>prefix+k)
    let present=has(s(prefix)) or keys.any(k=>has(s(k)))
    set text(lang:if english{"en"}else{"es"})
    title()
    if mode=="main" and named and authors.len()>0{authors.map(a=>a.name).join([, ]);parbreak()}
    if present{
      heading(numbering:none,if english{[Abstract]}else{[Resumen]})
      if has(s(prefix)){s(prefix);parbreak()}

      if has(s(keys.at(0))) or has(s(keys.at(1))){pair([Introduction and aim],[#s(keys.at(0)) #s(keys.at(1))])}
      for (i,lab) in ([Methods and materials],[Results],[Conclusions]).enumerate(){pair(lab,s(keys.at(i+2)))}

    }
    let kw=meta.keywords_list.join("; ")
    if has(kw){pair(if english{[Keywords]}else{[Palabras clave]},kw)}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}

    let heads=([Introduction],[Aim of the study],[Methods and materials],[Results],[Discussion],[Conclusions])
    let aliases=(([Introduction],),([Aim of the study],[Aim],[Objective]),([Methods and materials],[Materials and methods],[Methods]),([Results],),([Discussion],),([Conclusions],[Conclusion]))
    let keys=("introduction","aim","methods","results","discussion","conclusion")
    let extra(i)=if i==2{field([Ethics],s(if named{"ethics"}else{"ethics-blind"}),level:2);field([Informed consent],s(if named{"consent"}else{"consent-blind"}),level:2)}else if i==4{s("limitations");parbreak()}

    let idx=aliases.map(a=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in a))
    let has-extra(i)=if i==2{has(s("ethics")) or has(s("ethics-blind")) or has(s("consent")) or has(s("consent-blind"))}else if i==4{has(s("limitations"))}else{false}
    let emit(i)=if has(s(keys.at(i))) or has-extra(i){heading(numbering:none,heads.at(i));s(keys.at(i));parbreak();extra(i)}
    let done=()
    let active=none
    for (n,e) in nodes.enumerate(){
      if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
        if active!=none{extra(active);active=none}
        if n in idx {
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
  let cover()=if named{
    heading(numbering:none,l([Carta al Editor],[Author statement]))
    title()
    s("cover-letter");parbreak()

    field([Originality, permissions and author statement],s("originality-declaration"))
    field([Financial disclosure],fund)
    field([Suggested reviewers],s("reviewers"))
    pair([Reviewer contacts],g("reviewer_contacts"))

    field(l([Participación de cada persona autora],[Author contributions]),s("author-contributions"))
    field(l([Conflicto de intereses],[Competing interests]),conflict-value)
    field(l([Declaración de IA],[AI disclosure]),ai-value)
    for a in authors{a.name;parbreak()}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures"){
    capture(combined(),source-only:true)
    replay(if mode=="tables"{table}else{image})
    if mode=="figures"{field(l([Leyendas de figuras],[Figure legends]),s("figure-legends"))}
  }
  else{
    if mode=="complete" and named and (authors.len()>0 or ("author-contributions","author-contacts","funding","competing-interests").any(k=>has(s(k))) or has(fund) or has(conflict-value)){title-page();pagebreak(weak:true)}

    abstract-group()

    if mode=="complete" or g("image_position")=="inline"{combined()}else{capture(combined())}

    field(l([Disponibilidad de datos],[Data availability]),s(if named{"data-availability"}else{"data-availability-blind"}))
    field(l([Declaración de IA],[AI disclosure]),ai-value)
    if named{field(l([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    field(l([Conflicto de intereses],[Competing interests]),conflict-value)
    refs()

    field([Figure legends],s("figure-legends"))

    if mode=="complete"{supplement()}
    else if ("appendix","supplementary").any(k=>has(s(k))){l([Los anexos se entregan por separado. Seleccione Material suplementario.],[Appendices are supplied separately. Choose Supplementary material.]);parbreak()}
    if mode=="main" and named and (authors.len()>0 or ("funding","author-contributions","cover-letter").any(k=>has(s(k))) or has(fund)){l([Los datos de autoría y otras declaraciones se entregan en la Portada y Carta al Editor.],[Author details and declarations are supplied in the Title page and Author statement files.]);parbreak()}
    if mode=="complete" and named{
      field([Suggested reviewers],s("reviewers"));pair([Reviewer contacts],g("reviewer_contacts"));field([Originality statement],s("originality-declaration"))

      field(l([Carta al Editor],[Author statement]),s("cover-letter"))
    }
  }
}
