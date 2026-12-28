#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let fr=meta.lang_code=="fr"
  let tr(en,local)=if fr{local}else{en}
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let rtitle=if has(g("running_title")){g("running_title")}else{
    let words=meta.title.split(" ")
    let n=words.len()
    let short=words.slice(0,n).join(" ")
    while short.len() > 60 and n > 1{n -= 1;short=words.slice(0,n).join(" ")}
    short
  }
  let author-name(a)={
    let words=a.name.split(" ")
    if words.len() > 1{
      let initials=words.slice(0,-1).filter(has).map(x=>upper(x.first())+".").join(" ")
      upper(initials+" "+words.last())
    }else{upper(a.name)}
  }
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:(top:50mm,bottom:57mm,x:40mm),header-ascent:7mm,header:context{
    let p=counter(page).get().first()
    if p > 1{
      set text(size:9pt)
      set par(first-line-indent:0pt)
      let authors=if meta.is_blind or au.len()==0{[]}
      else if au.len()>3{[#author-name(au.first()) et al.]}
      else{au.map(author-name).join(", ")}
      if calc.odd(p){grid(columns:(12mm,1fr,12mm),[],align(center,rtitle),align(right,str(p)))}
      else{grid(columns:(12mm,1fr,12mm),str(p),align(center,authors),[])}
    }
  },footer:context{
    if counter(page).get().first()==1{
      set text(size:8pt)
      set par(first-line-indent:0pt)
      [Rom. Journ. Phys.#linebreak()Romanian Academy Publishing House#linebreak()ISSN: 1221-146X]
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:9mm,all:true),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:"1.1")
  show heading:set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:9pt,weight:"bold")
  show heading.where(level:1):set block(above:24pt,below:12pt)
  show heading.where(level:2):set text(size:9pt,weight:"regular")
  show heading.where(level:2):set block(above:18pt,below:12pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):h=>upper(h)
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set block(above:12pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ – ])
  show figure.where(kind:table):set figure(supplement:emph(tr([Table],[Tableau])),numbering:n=>emph(numbering("1",n)))
  show figure.where(kind:table):set figure.caption(position:top,separator:[#linebreak()#v(3pt)])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set block(above:6pt,below:12pt)
  set table(align:center+horizon,stroke:.5pt)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:1.35pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt)
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  {
    set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:3pt)
    v(48pt)
    align(center,text(size:11pt,upper(meta.title)))
    if not meta.is_blind and au.len()>0{
      v(24pt)
      align(center,text(size:9pt,{
        for (i,a) in au.enumerate(){
          author-name(a)
          let af=a.at("affiliation",default:"")
          if affs.len()>1 and has(af){super(str(affs.position(x=>x==af)+1))}
          if i < au.len()-1{[, ]}
        }
      }))
      for (i,af) in affs.enumerate(){
        v(6pt)
        align(center,text(size:9pt,style:"italic",[
          #if affs.len()>1{super(str(i+1))} #af
        ]))
        for a in au.filter(a=>a.at("affiliation",default:"")==af){
          let email=a.at("email",default:"")
          if has(email){align(center,text(size:9pt,style:"italic",[Email: #email]))}
        }
      }
      for a in au.filter(a=>not has(a.at("affiliation",default:""))){
        let email=a.at("email",default:"")
        if has(email){align(center,text(size:9pt,style:"italic",[Email: #email]))}
      }
    }
    if has(g("received")){
      v(6pt)
      align(center,text(size:9pt,style:"italic",[#tr([Received],[Reçu le]) #g("received")]))
    }
  }
  if has(s("abstract")){
    v(24pt)
    block(inset:(x:9mm),{
      set text(size:9pt)
      set par(first-line-indent:(amount:9mm,all:true),leading:1.35pt,justify:true)
      [*#tr([Abstract],[Résumé]).* #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0 or has(g("pacs")){
    v(6pt)
    block(inset:(left:9mm),{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:6pt)
      if meta.keywords_list.len()>0{[_#tr([Key words],[Mots-clés]):_ #meta.keywords_list.join(", ")]}
      if has(g("pacs")){parbreak();[_PACS:_ #g("pacs")]}
    })
  }
  if has(s("introduction")){heading(level:1,[Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading(level:1,[Conclusions]);s("conclusion")}
  s("figures")
  s("tables")
  s("figure-legends")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Annexe]))
    show heading.where(level:1):h=>upper([
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:n=>emph(nr(n)))
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if not meta.is_blind{
    if has(s("acknowledgements")){
      block(text(size:9pt,[_#tr([Acknowledgements],[Remerciements])._ #s("acknowledgements")]))
    }
    field(tr([Funding],[Financement]),s("funding"))
    field(tr([Author note],[Note des auteurs]),s("author-note"))
  }
  field(tr([Conflict of interest],[Conflits d’intérêts]),s("competing-interests"))
  field(tr([Data availability],[Disponibilité des données]),s("data-availability"))
  field(tr([Ethics],[Éthique]),s("ethics-statement"))
  if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,tr([REFERENCES],[RÉFÉRENCES]))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    oni-bib-default(mode:"grid",entries:slots.at("bib_entries",default:()).sorted(key:e=>e.index),leading:1.35pt,entry-spacing:1.35pt)
  }
}
