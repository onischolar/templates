#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",default:"main")
  let en=meta.lang_code.starts-with("en")
  let tr(es,eng)=if en{eng}else{es}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:1):it=>{pagebreak(weak:true);it}
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]),numbering:"I")
  set figure(gap:4pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let label(lab,content)=if has(content){block(width:100%)[#strong[#lab:] #content]}
  let field(lab,content,level:1)=if has(content){heading(numbering:none,level:level,lab);content}
  let title-info()={
    let es-title=if en{m("title_es")}else{meta.title}
    let en-title=if en{meta.title}else{m("title_en")}
    if has(es-title){block(width:100%,sticky:true,strong(es-title))}
    if has(en-title) and en-title!=es-title{block(width:100%,sticky:true,text(lang:"en",strong(en-title)))}
    label(tr([Título corto],[Running title]),m("short_title"))
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(z=>z.at("name",default:"")).filter(has)
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{
        block(width:100%,{
          for (i,a) in authors.enumerate(){
            if i>0{[; ]}
            a.name
            if units(a).len()>0{super(units(a).map(u=>str(orgs.position(z=>z==u)+1)).join(","))}
          }
        })
        for (i,u) in orgs.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
        for a in authors{
          if has(a.at("orcid",default:"")){label([ORCID],[#a.name: #a.orcid])}
          if has(a.at("email",default:"")){label(tr([Correo electrónico],[Email]),[#a.name: #a.email])}
        }
      }
      label(tr([Créditos de autoría],[Author credentials]),m("author_credits"))
      if has(m("corresponding_address")){label(tr([Correspondencia],[Correspondence]),m("corresponding_address"))}
      label(tr([Teléfono y fax],[Telephone and fax]),m("corresponding_phone"))
      if mode=="main" or mode=="complete" or mode=="title-page"{
        
      }
    }
    
  }
  let mix(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  let abstract-part(lang,main:false)={
    let spanish=lang=="es"
    let native=s(if spanish{"abstract-es"}else{"abstract-en"})
    let general=if main{s("abstract")}else{none}
    let groups=(("introduction",[Introducción],[Introduction]),("aim",[Objetivos],[Objectives]),("methods",[Material y métodos],[Materials and methods]),("results",[Resultados],[Results]),("conclusion",[Conclusiones],[Conclusions]))
    let content=groups.map(((k,es,eng))=>(
      if spanish{es}else{eng},
      mix(if main{s("abstract-"+k)}else{none},s("abstract-"+lang+"-"+k))
    ))
    if has(general) or has(native) or content.any(v=>has(v.last())){
      heading(numbering:none,if spanish{[Resumen]}else{[Abstract]})
      set text(lang:lang)
      if has(general){general;parbreak()}
      if has(native){native;parbreak()}
      for (lab,value) in content{label(lab,value)}
    }
    let other=m(if spanish{"keywords_es"}else{"keywords_en"})
    let main-keys=if main{meta.keywords_list.join("; ")}else{""}
    let keys=if has(main-keys) and has(other) and other!=main-keys{[#main-keys; #other]}else if has(main-keys){main-keys}else{other}
    if has(keys){block(width:100%)[#strong[#if spanish{[Palabras clave]}else{[Keywords]}:] #keys]}
  }
  let abstract-page()={
    // Both languages belong to the abstract section.
    abstract-part("es",main:not en)
    abstract-part("en",main:en)
  }
  let has-disclosures=has(s(if named{"ethical-approval"}else{"anonymous-ethical-approval"})) or has(s("statistics"))
  let disclosures()={
    field(tr([Aprobación ética],[Ethical approval]),s(if named{"ethical-approval"}else{"anonymous-ethical-approval"}),level:2)
    field(tr([Análisis estadístico],[Statistical analysis]),s("statistics"),level:2)
  }
  let body-sections()={
    let groups=((tr([Introducción],[Introduction]),"introduction",([Introducción],[Introduction])),
      (tr([Material y métodos],[Materials and methods]),"methods",([Métodos],[Material y métodos],[Materials and methods],[Methods])),
      (tr([Resultados],[Results]),"results",([Resultados],[Results])),
      (tr([Discusión],[Discussion]),"discussion",([Discusión],[Discussion])))
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let method-end=if idx.at(1)!=none{range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)}else{none}
    let emitted=()
    for (i,e) in nodes.enumerate(){
      if i==method-end{disclosures()}
      let g=idx.position(v=>v==i)
      if g!=none{
        for k in range(0,g){
          if idx.at(k)==none and k not in emitted{
            field(groups.at(k).first(),s(groups.at(k).at(1)))
            if k==1{
              if not has(s("methods")) and has-disclosures{heading(numbering:none,groups.at(1).first())}
              disclosures()
            }
            emitted.push(k)
          }
        }
      }
      e
      if g!=none and has(s(groups.at(g).at(1))){s(groups.at(g).at(1));parbreak()}
    }
    for k in range(groups.len()){
      if idx.at(k)==none and k not in emitted{
        field(groups.at(k).first(),s(groups.at(k).at(1)))
        if k==1{
          if not has(s("methods")) and has-disclosures{heading(numbering:none,groups.at(1).first())}
          disclosures()
        }
      }
    }
    if idx.at(1)!=none and method-end==none{disclosures()}
    if has(s("conclusion")) or has(s("conclusions")){
      if has(s("conclusion")){s("conclusion");parbreak()}
      if has(s("conclusions")){s("conclusions");parbreak()}
    }
  }
  let backmatter()={
    let acknowledgments=if named{s("acknowledgements")}else{none}
    if has(acknowledgments) or has(s("ai-disclosure")){
      heading(numbering:none,tr([Agradecimientos],[Acknowledgments]))
      if has(acknowledgments){acknowledgments;parbreak()}
      if has(s("ai-disclosure")){label(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),s("ai-disclosure"))}
    }
    if named{
      if not has(acknowledgments) and not has(s("ai-disclosure")) and ("author-contributions","funding","conflict-of-interest").any(k=>has(s(k))){heading(numbering:none,tr([Declaraciones],[Declarations]))}
      field(tr([Contribución de autores],[Author contributions]),s("author-contributions"),level:2)
      field(tr([Fuentes de apoyo],[Sources of support]),s("funding"),level:2)
      field(tr([Conflictos de interés],[Conflicts of interest]),s("conflict-of-interest"),level:2)
    }
    if not named and has(s("anonymous-conflict-of-interest")){
      if not has(s("ai-disclosure")){heading(numbering:none,tr([Declaraciones],[Declarations]))}
      field(tr([Conflictos de interés],[Conflicts of interest]),s("anonymous-conflict-of-interest"),level:2)
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referencias],[References]))
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.3in)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Apéndice],[Appendix]) #numbering("A",n.first())]}
      else{numbering("A.1",..n)}
    },supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let num=[#f.supplement #n]
      pdf.artifact([#metadata((kind:f.kind,num:num,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
      if not source-only{
        if f.kind==table{block(width:100%,tr([Insertar #num aquí. El cuadro se incluye al final del manuscrito.],[Insert #num here. The table appears at the end of the manuscript.]))}
        else{block(width:100%,tr([Insertar #num aquí. La figura se incluye en la exportación independiente de figuras y el pie aparece al final del manuscrito.],[Insert #num here. Upload it separately; the legend appears at the end of the manuscript.]))}
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<art-item>#if not source-only{block(width:100%,tr([El cuadro se incluye al final del manuscrito.],[The table appears at the end of the manuscript.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<art-item>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("main","complete") or i>0) and (not legends or i==0){pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,align(left,[#if has(item.num){strong(item.num);if has(item.title){[. ]}}#item.title]))}else{none}
      if kind==table{cap;item.body}
      else if legends{cap}
      else{align(center,item.body);cap}
      if has(item.translated){item.translated}
      if has(item.note){item.note}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode=="title-page"{title-info()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    replay(if mode=="tables"{table}else{image},legends:mode=="legends")
    capture({body-sections();s("tables");s("figures");appendix()},source-only:true)
    if mode=="legends" and has(s("figure-legends")){field(tr([Pies de figura],[Figure legends]),s("figure-legends"))}
  }
  else{
    title-info()
    pagebreak(weak:true)
    abstract-page()
    pagebreak(weak:true)
    capture({body-sections();s("tables");s("figures")})
    backmatter()
    refs()
    capture(appendix())
    replay(table)
    replay(image,legends:mode!="complete")
    if has(s("figure-legends")){
      field(tr([Pies de figura],[Figure legends]),s("figure-legends"))
    }
  }
}
