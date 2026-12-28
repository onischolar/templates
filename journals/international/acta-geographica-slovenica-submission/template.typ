#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let sl=meta.lang_code=="sl"
  let tr(en,local)=if sl{local}else{en}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,justify:true,leading:1.5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Slika]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Preglednica]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[: ])
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.5pt)
  set math.equation(numbering:"(1)")
  show footnote:it=>{
    [ (#tr([Footnotes are not accepted; integrate this note into the text:],[Opombe pod črto niso dovoljene; vključite opombo v besedilo:]) #it.body)]
  }
  show footnote.entry:none
  set footnote.entry(separator:none)
  let field(n,b)=if has(b){heading(numbering:none,n);b}
  block(width:100%,stroke:.5pt,inset:6pt,{
    set par(justify:false,spacing:4pt)
    strong(tr([Place for editor’s comments:],[Prostor za pripombe urednika:]))
    v(14pt)
    strong(tr([Place for author’s comments:],[Prostor za pripombe avtorja:]))
    if named and has(g("author_comments")){parbreak();g("author_comments")}else{v(14pt)}
  })
  block(above:10pt,below:5pt,sticky:true,strong(upper(meta.title)))
  if au.len()>0{
    au.map(a=>a.name).join(", ")
    parbreak()
  }
  if has(g("intro_fig_name")){
    [#tr([Introductory figure:],[Uvodna slika:]) #g("intro_fig_name")]
    parbreak()
  }
  s("introductory-figure")
  if has(g("intro_fig_caption")){g("intro_fig_caption");parbreak()}
  if named and has(g("intro_fig_credit")){g("intro_fig_credit");parbreak()}
  if named and au.len()>0{
    block(above:8pt,below:5pt,{
      set par(spacing:4pt)
      strong(au.map(a=>a.name).join(", "))
      parbreak()
      for a in au{
        let af=a.at("affiliation",default:"")
        let em=a.at("email",default:"")
        let orc=a.at("orcid",default:"")
        if has(af) or has(em) or has(orc){
          [#a.name#if has(af){[, #af]}#if has(em){[, #em]}#if has(orc){[, #orc]}]
          parbreak()
        }
      }
    })
  }
  field(tr([Highlights of the article],[Poudarki članka]),s("highlights"))
  block(above:10pt,below:5pt,sticky:true,strong(meta.title))
  if has(s("abstract")){
    [#tr([ABSTRACT],[IZVLEČEK]): #s("abstract")]
    parbreak()
  }
  if meta.keywords_list.len()>0{
    parbreak()
    [#tr([KEYWORDS],[KLJUČNE BESEDE]): #meta.keywords_list.join(", ")]
  }
  if has(g("title_sl")) or has(s("abstract-sl")) or has(g("keywords_sl")){
    v(8pt)
    if has(g("title_sl")){strong(g("title_sl"));parbreak()}
    if has(s("abstract-sl")){[IZVLEČEK: #s("abstract-sl")];parbreak()}
    if has(g("keywords_sl")){[KLJUČNE BESEDE: #g("keywords_sl")];parbreak()}
  }
  if has(g("title_en")) or has(s("abstract-en")) or has(g("keywords_en")){
    v(8pt)
    if has(g("title_en")){strong(g("title_en"));parbreak()}
    if has(s("abstract-en")){[ABSTRACT: #s("abstract-en")];parbreak()}
    if has(g("keywords_en")){[KEYWORDS: #g("keywords_en")];parbreak()}
  }
  if has(s("introduction")){heading(tr([Introduction],[Uvod]));s("introduction")}
  s("body")
  if has(s("conclusion")){heading(tr([Conclusion],[Sklep]));s("conclusion")}
  s("figures")
  s("tables")
  s("figure-legends")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Priloga]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:9pt,below:5pt,[
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named{
    field(tr([Acknowledgments],[Zahvala]),s("acknowledgements"))
    field(tr([Author contributions],[Prispevki avtorjev]),s("author-contributions"))
    field(tr([Funding],[Financiranje]),s("funding"))
    field(tr([Author note],[Opomba avtorja]),s("author-note"))
  }
  field(tr([Conflict of interest],[Navzkrižje interesov]),s("competing-interests"))
  field(tr([Data availability],[Dostopnost podatkov]),s("data-availability"))
  field(tr([Ethics],[Etika]),s("ethics-statement"))
  if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(numbering:none,tr([References],[Viri in literatura]))
    let manual=slots.at("bib_manual",default:none)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:5pt)}
    else if has(manual){manual}
  }
}
