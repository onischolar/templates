#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let words=(
    en:(
      "limit":"SAA online abstract — up to 200 words. Title in title case; up to five authors; first author presents. English, Spanish, Portuguese or French are accepted.",
      "images-note":"The abstract form is text; illustrations remain in this checking copy for preparing the presentation.",
      "images-head":"Images and tables (checking copy)",
      "see-images":"see Images and tables below (checking copy).",
      "bare-table":"Uncaptioned table — see Images and tables below (checking copy).",
      "figure":"Figure",
      "table":"Table",
      "disclosure":"Disclosures",
      "translation":"Optional English translation",
      "translation-note":"Send the English translation to SAA separately if desired.",
      "refs":"References (checking copy)",
      "refs-note":"The public abstract instructions do not specify a separate bibliography field. References are retained here for checking.",
      "support":"Additional checking material",
      "support-note":"These details are retained outside the submitted abstract text.",
      "ack":"Acknowledgements",
      "fund":"Funding",
      "form":"Form and checking details",
      "topic":"Topic:",
      "presentation":"Presentation type:",
      "keywords":"Keywords (checking copy):",
      "extra":"Additional checking material",
      "appendix-note":"No separate appendix field is specified. This material remains in the checking copy.",
      "appendix":"Appendix",
      "supplement":"Supplementary material",
      "human-yes":"This presentation will include images of human remains.",
      "human-no":"This presentation will not include images of human remains."
    ),
    es:(
      "limit":"Resumen en línea SAA: máximo 200 palabras. Título con mayúsculas iniciales en palabras clave; hasta cinco autores, presenta el primero. Se admiten inglés, español, portugués y francés.",
      "images-note":"El formulario de resumen es textual; las ilustraciones se conservan en esta copia de revisión para preparar la presentación.",
      "images-head":"Figuras y tablas (copia de revisión)",
      "see-images":"véanse las figuras y tablas abajo (copia de revisión).",
      "bare-table":"Tabla sin título: véanse las figuras y tablas abajo.",
      "figure":"Figura",
      "table":"Tabla",
      "disclosure":"Declaraciones",
      "translation":"Traducción opcional al inglés",
      "translation-note":"Si se desea, envíe la traducción inglesa por separado a la SAA.",
      "refs":"Referencias (copia de revisión)",
      "refs-note":"Las normas del resumen no especifican un campo bibliográfico. Las referencias se conservan para la revisión.",
      "support":"Material adicional de revisión",
      "support-note":"Estos datos se conservan fuera del texto del resumen.",
      "ack":"Agradecimientos",
      "fund":"Financiación",
      "form":"Datos del formulario",
      "topic":"Tema:",
      "presentation":"Tipo de presentación:",
      "keywords":"Palabras clave (copia de revisión):",
      "extra":"Material adicional de revisión",
      "appendix-note":"No se especifica un campo para apéndices. Este material se conserva en la copia de revisión.",
      "appendix":"Apéndice",
      "supplement":"Material suplementario",
      "human-yes":"Esta presentación incluirá imágenes de restos humanos.",
      "human-no":"Esta presentación no incluirá imágenes de restos humanos."
    ),
    pt:(
      "limit":"Resumo on-line da SAA: até 200 palavras. Título com iniciais maiúsculas nas palavras principais; até cinco autores; o primeiro apresenta. Inglês, espanhol, português ou francês são aceitos.",
      "images-note":"O formulário de resumo é textual; as ilustrações permanecem nesta cópia de revisão para preparar a apresentação.",
      "images-head":"Figuras e tabelas (cópia de revisão)",
      "see-images":"veja figuras e tabelas abaixo (cópia de revisão).",
      "bare-table":"Tabela sem título: veja figuras e tabelas abaixo.",
      "figure":"Figura",
      "table":"Tabela",
      "disclosure":"Declarações",
      "translation":"Tradução opcional em inglês",
      "translation-note":"Se desejar, envie a tradução inglesa separadamente à SAA.",
      "refs":"Referências (cópia de revisão)",
      "refs-note":"As normas do resumo não especificam campo bibliográfico. As referências são mantidas para revisão.",
      "support":"Material adicional de revisão",
      "support-note":"Esses dados são mantidos fora do texto do resumo.",
      "ack":"Agradecimentos",
      "fund":"Financiamento",
      "form":"Dados do formulário",
      "topic":"Tema:",
      "presentation":"Tipo de apresentação:",
      "keywords":"Palavras-chave (cópia de revisão):",
      "extra":"Material adicional de revisão",
      "appendix-note":"Não há campo de apêndice especificado. Este material permanece na cópia de revisão.",
      "appendix":"Apêndice",
      "supplement":"Material suplementar",
      "human-yes":"Esta apresentação incluirá imagens de restos humanos.",
      "human-no":"Esta apresentação não incluirá imagens de restos humanos."
    ),
    fr:(
      "limit":"Résumé en ligne SAA : 200 mots maximum. Titre avec majuscules initiales aux mots principaux ; cinq auteurs au plus, le premier présente. Anglais, espagnol, portugais ou français acceptés.",
      "images-note":"Le formulaire de résumé est textuel ; les illustrations restent dans cette copie de révision pour préparer la présentation.",
      "images-head":"Figures et tableaux (copie de révision)",
      "see-images":"voir figures et tableaux ci-dessous (copie de révision).",
      "bare-table":"Tableau sans titre : voir figures et tableaux ci-dessous.",
      "figure":"Figure",
      "table":"Tableau",
      "disclosure":"Déclarations",
      "translation":"Traduction anglaise facultative",
      "translation-note":"Envoyer séparément à la SAA la traduction anglaise si souhaité.",
      "refs":"Références (copie de révision)",
      "refs-note":"Les consignes ne précisent pas de champ bibliographique. Les références sont conservées pour révision.",
      "support":"Matériel supplémentaire de révision",
      "support-note":"Ces éléments restent hors du texte du résumé.",
      "ack":"Remerciements",
      "fund":"Financement",
      "form":"Données du formulaire",
      "topic":"Thème :",
      "presentation":"Type de présentation :",
      "keywords":"Mots-clés (copie de révision) :",
      "extra":"Matériel supplémentaire de révision",
      "appendix-note":"Aucun champ d’annexe n’est précisé. Ce matériel reste dans la copie de révision.",
      "appendix":"Annexe",
      "supplement":"Matériel supplémentaire",
      "human-yes":"Cette présentation comportera des images de restes humains.",
      "human-no":"Cette présentation ne comportera pas d’images de restes humains."
    )
  )
  let t(k)=words.at(meta.lang_code,default:words.en).at(k)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3.6pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",t))
  let target(kind, n) = label("saa-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
  let collect(f) = context {
    let parts = oni-parts(f)
    let item = (
      origin: f.location(),
      kind: f.kind,
      n: counter(figure.where(kind: f.kind)).at(f.location()).first(),
      body: if parts == none { f.body } else { parts.body },
      title: if parts == none { if f.caption == none { none } else { f.caption.body } } else { parts.title },
      translated: if parts == none { none } else { parts.translated },
      note: if parts == none { none } else { parts.note },
      footnotes: if parts == none { none } else { parts.footnotes },
    )
    pdf.artifact([#metadata(item)<saa-deferred>])
    block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n — #t("see-images")])
  }
  let bare(tbl) = {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: tbl, title: none, translated: none, note: none, footnotes: none))<saa-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, t("bare-table")))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<saa-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<saa-deferred>).map(x=>x.value)
    if items.len()>0 {
      heading(numbering:none,t("images-head"))
      notice(t("images-note"))
    }
    for item in items{
      if item.n!=none{anchor(item)}
      if item.kind==table and item.title!=none{block(width:100%,sticky:true,below:5pt,[#t("table") #item.n. #item.title])}
      if item.kind==image{align(center,item.body)}else{item.body}
      if item.kind==image and item.title!=none{block(width:100%,above:5pt,[#t("figure") #item.n. #item.title])}
      if item.translated!=none{block(width:100%,item.translated)}
      if item.note!=none{block(width:100%,item.note)}
      item.footnotes
      parbreak()
    }
  }
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let marks=unit(a).map(u=>str(units.position(v=>v==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))
    for (i,u) in units.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u]))}
    for a in authors.filter(a=>has(a.at("email",default:""))){block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))}
  }
  notice(t("limit"))
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("body")){s("body");parbreak()}
    if g("human_remains")=="yes"{block(width:100%,t("human-yes"))}
    if g("human_remains")=="no"{block(width:100%,t("human-no"))}
    s("figures")
    s("tables")
  }
  replay()
  if has(s("english-translation")){heading(t("translation"));notice(t("translation-note"));s("english-translation")}
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){heading(t("disclosure"));disclosure}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(t("refs"))
    notice(t("refs-note"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(t("support"))
    notice(t("support-note"))
    section("acknowledgements",t("ack"))
    section("funding",t("fund"))
  }
  if has(g("session")) or has(g("presentation")) or meta.keywords_list.len()>0{
    heading(t("form"))
    field(t("topic"),g("session"))
    field(t("presentation"),g("presentation"))
    if meta.keywords_list.len()>0{field(t("keywords"),meta.keywords_list.join("; "))}
  }
  if has(s("appendix")) or has(s("supplementary")){heading(t("extra"));notice(t("appendix-note"))}
  if has(s("appendix")){
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(t("extra"))}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",t("supplement"))
}
