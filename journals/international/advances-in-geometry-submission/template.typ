#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let short-title()={
    let title=g("short_title",d:meta.title)
    if not has(title){title=meta.title}
    if title.clusters().len()<=80{title}else{
      let words=title.split(" ")
      let fit=words.fold((text:"",done:false),(a,w)=>{
        let joined=if a.text==""{w}else{a.text+" "+w}
        if a.done{a}else if joined.clusters().len()<=77{(text:joined,done:false)}else{(text:a.text,done:true)}
      }).text
      if fit==""{title.clusters().slice(0,77).join("")+"…"}else{fit+"…"}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:280mm,margin:(inside:18mm,outside:37mm,top:23mm,bottom:24mm),
    numbering:none,header:context{
      let n=counter(page).get().first()
      set text(font:("Latin Modern Sans",)+latin-sans,size:8pt)
      pdf.artifact(if calc.rem(n,2)==1{align(right,[#short-title() #h(12pt) #n])}else{align(left,[#n #h(12pt) #short-title()])})
    })
  set text(font:("Latin Modern Roman",)+latin-serif,size:9.5pt,lang:"en",top-edge:9.5pt,bottom-edge:0pt)
  set par(leading:3.5pt,spacing:3.5pt,justify:true,first-line-indent:1em)
  set heading(numbering:"1.1")
  show heading:set text(font:("Latin Modern Sans",)+latin-sans,size:15pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set block(above:13pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:9.5pt,style:"italic")
  show heading.where(level:4):set text(size:9.5pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:9.5pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let pair(label,value)=if has(value){block(width:100%,[#strong(label): #value])}
  let title()={
    set par(first-line-indent:0pt,justify:false)
    if named and authors.len()>0{block(width:100%,below:7pt,text(font:("Latin Modern Sans",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,authors.map(a=>a.name).join(", ")))}
    block(width:100%,below:13pt,sticky:true,{
      set par(leading:5pt,spacing:5pt)
      text(font:("Latin Modern Sans",)+latin-sans,size:22pt,weight:"bold",top-edge:1em,bottom-edge:0pt,meta.title)
    })
  }
  let addresses()=if named and authors.len()>0{
    for a in authors{
      block(width:100%,above:7pt,{
        set par(first-line-indent:0pt,justify:false)
        strong(a.name)
        if units(a).len()>0{linebreak();units(a).join("; ")}
        for k in ("department","location","address","email","orcid"){
          let value=a.at(k,default:"")
          if has(value) and not units(a).any(u=>u==value){linebreak();value}
        }
      })
    }
    if has(s("author-note")){s("author-note")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.5pt,leading:3.5pt,entry-spacing:3.5pt,hanging-indent:14pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let b=s("appendix")
    let nodes=b.at("children",default:(b,))
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    b
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<advg-art>])
      if not source-only{
        block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n about here.])
        if has(item.title){block(width:100%,[#strong([#item.supplement #item.n.]) #item.title])}
        if has(item.translated){block(item.translated)}
        if has(item.note){block(item.note)}
        item.footnotes
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<advg-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<advg-source-note>).any(m=>m.value==e.note.location()){e}
  let replay()=context{
    for (i,p) in query(<advg-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,p.body)
      if has(p.title){block(width:100%,above:5pt,below:4pt,[#strong([#p.supplement #p.n.]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  if mode=="figures"{set footnote.entry(separator:none);capture(body(),source-only:true);replay();s("figure-legends");return}
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"));addresses()};return}
  if mode=="supplement"{field([Supplementary material],s("supplementary"));refs();return}
  title()
  pair([Abstract],s("abstract"))
  pair([Mathematics Subject Classification 2010],g("msc"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  if mode=="main"{capture(body())}else{body()}
  if named{field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"))}
  field([Conflict of interest],s(if named{"competing-interests"}else{"competing-interests-blind"}))
  field([Additional figure legends],s("figure-legends"))
  refs()
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);field([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
  addresses()
}
