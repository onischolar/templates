#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "manuscript",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let fr=meta.lang_code=="fr"
  let word(en, french)=if fr{french}else{en}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:g("paper_size",d:"us-letter"),margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:(..nums)=>if nums.pos().len()==1{numbering("1.",..nums.pos())}else{numbering("1.1.1",..nums.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:leading+4pt,below:leading,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:leading)
  show figure.where(kind:table):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(t,k)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title)=if has(t){
    block(width:100%,above:0pt,below:leading,sticky:true,align(center,strong(t)))
  }
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let ids=aff(a)
      block(width:100%,sticky:true,align(center,a.name))
      if ids.len()>0{block(width:100%,align(center,ids.join("; ")))}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")){
        if has(field){block(width:100%,align(center,field))}
      }
    }
  }
  let private()={
    section(word("Acknowledgements","Remerciements"),"acknowledgements")
    section(word("Funding","Financement"),"funding")
    if has(s("conflicts")){section(word("Competing interests","Conflits d’intérêts"),"conflicts")}
    else if g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none,word("Competing interests","Conflits d’intérêts"))
      word("The author(s) declare none.","Les auteurs déclarent n’avoir aucun conflit d’intérêts.")
    }
    section(word("Ethics","Éthique"),"ethics")
    section(word("Author biography","Biographie"),"author-bio")
    section(word("Originality and previous dissemination","Originalité et diffusion antérieure"),"originality")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,word("References","Références"))
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:word("Appendix","Annexe"))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[#word("Appendix","Annexe") #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let app-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){
      heading[Appendix]
    }
    contents
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none,word("Abstract","Résumé"))
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:leading,[#strong(word("Keywords:","Mots-clés :")) #meta.keywords_list.join(", ")])
    }
  }
  if mode=="title"{
    front-title()
    authors-block()
    private()
  }else if mode=="supplement"{
    front-title(t:word("Supplementary material","Matériel supplémentaire"))
    s("supplement")
  }else{
    front-title()
    if named{authors-block()}
    abstract()
    s("body")
    s("tables")
    s("figures")
    appendix()
    if named{private()}
    section(word("Data availability","Disponibilité des données"),"data-availability")
    section(word("AI declaration","Déclaration concernant l’IA"),"ai-declaration")
    refs()
    section(word("Literary Works Cited","Œuvres littéraires citées"),"literary-works")
    if has(s("supplement")){
      if mode=="review-copy"{section(word("Supplementary material","Matériel supplémentaire"),"supplement")}
      else{block(above:leading,emph(word("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément. Choisissez Matériel supplémentaire dans les options d’exportation.")))}
    }
  }
}
