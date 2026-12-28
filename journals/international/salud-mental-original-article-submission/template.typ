#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.] ]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]] ]
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    if has(m("title_es")){block(width:100%,sticky:true,align(center,text(lang:"es",m("title_es"))))}
    if has(m("short_title")){block(width:100%)[#strong[Short title:] #m("short_title")]}
    if has(m("short_title_es")){block(width:100%)[#strong[Título abreviado:] #text(lang:"es",m("short_title_es"))]}
  }
  let title-page()={
    titles()
    set par(first-line-indent:0pt)
    if people.len()>0{
      let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      let units=people.map(affs).flatten().dedup()
      block(width:100%,{
        for (i,a) in people.enumerate(){
          if i>0{[, ]}
          a.name
          super(affs(a).map(u=>str(units.position(x=>x==u)+1)).join(","))
        }
      })
      for (i,u) in units.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
      for a in people{
        if has(a.at("orcid",default:"")){block(width:100%)[#a.name — ORCID: #a.orcid]}
      }
      let cor=if has(m("corresponding_name")){people.find(a=>a.name==m("corresponding_name"))}else{people.find(a=>has(a.at("email",default:"")))}
      if cor!=none or has(m("corresponding_name")) or has(m("corresponding_address")) or has(m("corresponding_phone")){
        v(15.6pt)
        block(width:100%,sticky:true,strong[Correspondence])
        if has(m("corresponding_name")){block(width:100%,m("corresponding_name"))}else if cor!=none{block(width:100%,cor.name)}
        if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
        if has(m("corresponding_phone")){block(width:100%)[Phone: #m("corresponding_phone")]}
        if cor!=none and has(cor.at("email",default:"")){block(width:100%)[E-mail: #cor.email]}
      }
    }else if not blind{
      if has(m("corresponding_name")) or has(m("corresponding_address")) or has(m("corresponding_phone")){
        block(width:100%,sticky:true,strong[Correspondence])
        if has(m("corresponding_name")){block(width:100%,m("corresponding_name"))}
        if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
        if has(m("corresponding_phone")){block(width:100%)[Phone: #m("corresponding_phone")]}
      }
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field([Abstract],s("abstract"))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#emph[Keywords:] #m("keywords_list").join(", ")]}
    field([Resumen],if has(s("abstract-es")){text(lang:"es",s("abstract-es"))})
    if has(m("keywords_es")){block(width:100%)[#emph[Palabras clave:] #text(lang:"es",m("keywords_es"))]}
  }
  let declarations()={
    let funding=if blind{s("funding-blind")}else{s("funding")}
    let conflict=if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")}
    heading(numbering:none,[Funding])
    if has(funding){funding}else if m("funding_status")=="none"{[None.]}
    heading(numbering:none,[Conflicts of interest])
    if has(conflict){conflict}else if m("conflict_status")=="none"{[The authors declare that they have no conflicts of interest.]}
    if not blind{field([Acknowledgments],s("acknowledgements"))}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[Appendix #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    oni-run-in-headings(s("appendix"))
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<sm-art>])
      block(width:100%,align(center,[(INSERT #upper(f.supplement) #n HERE)]))
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<sm-art>
      #block(width:100%,align(center,[(INSERT UNNUMBERED TABLE HERE)]))
    ])
    content
  }
  let replay()=context{
    let entries=query(<sm-art>).map(x=>x.value)
    for kind in (table,image){
      for item in entries.filter(x=>x.kind==kind){
        pagebreak(weak:true)
        if has(item.num){
          block(width:100%,above:0pt,below:6pt,sticky:true,{
            set par(first-line-indent:0pt)
            strong(item.num)
            parbreak()
            if has(item.title){emph(item.title)}
          })
        }
        if kind==image{align(center,item.body)}else{item.body}
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  if mode=="title"{title-page()}
  else if mode=="cover-letter"{
    titles()
    if not blind{field([Cover letter],s("cover-letter"));field([Suggested reviewers],s("reviewer-suggestions"))}
  }else{
    title-page()
    if has(s("abstract")) or has(s("abstract-es")) or has(s("body")) or has(s("bibliography")){
      pagebreak(weak:true)
      abstracts()
      if has(s("body")){pagebreak(weak:true);capture(oni-run-in-headings(s("body")))}
      field([Discussion and Conclusion],s("conclusions"))
      declarations()
      if has(s("bibliography")){
        pagebreak(weak:true)
        heading(numbering:none,[References])
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
      }
      capture(appendix())
      capture(s("tables"))
      capture(s("figures"))
      replay()
      if not blind and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){
        if mode=="complete"{pagebreak(weak:true);field([Cover letter],s("cover-letter"));field([Suggested reviewers],s("reviewer-suggestions"))}
        else{block(width:100%,[The cover letter and reviewer suggestions are included in the Cover letter export.])}
      }
    }
  }
}
