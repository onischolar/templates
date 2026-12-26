#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let fi=val("language")=="fi"
  let tr(f,e,l:fi)=if l {f}else{e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let degree=val("degree_name")
  let kind=if val("degree")=="master" {tr([YAMK-opinnäytetyö],[Master's thesis])}else{tr([Opinnäytetyö],[Thesis])}
  let school=tr([Metropolia Ammattikorkeakoulu],[Metropolia University of Applied Sciences])
  let size=if fi {12pt}else{11pt}
  let leading=if fi {8.7pt}else{7.95pt}
  let work=("abstract","abstract-fi","abstract-en","body","bibliography","appendix").any(has)
  let main=("body","bibliography","appendix").any(has)
  show:oni-academic-defaults.with(table-align:left)
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:30mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:size,lang:if fi {"fi"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:leading,spacing:leading+18pt,first-line-indent:0pt)
  block(width:100%,height:100%,{
    set par(justify:false,leading:4pt,spacing:0pt)
    // Keep the source cover content positions. Text treatment replaces the institutional logo.
    v(11mm)
    text(size:28pt,weight:"bold",fill:rgb("#9b3223"),[Metropolia])
    let cover-info=block(width:100%,{
    if names.len()>0 {text(size:14pt,names.join(", "));v(15pt)}else{v(29pt)}
    text(size:26pt,fill:rgb("#9b3223"),title)
    if val("subtitle")!="" {v(12pt);text(size:18pt,val("subtitle"))}
    v(40pt)
    text(size:12pt,{
      set par(leading:10pt,spacing:0pt)
      school
      if degree!="" {linebreak();degree}
      if val("programme")!="" {linebreak();val("programme")}
      linebreak()
      kind
      if val("term")!="" {linebreak();val("term")}
    })
    })
    context {
      let h=measure(cover-info,width:150mm).height
      let preferred=if fi {107mm}else{93mm}
      v(calc.max(10mm,calc.min(preferred,247mm - 11mm - 28pt - h - 10mm)))
      cover-info
    }
  })
  if work {
    pagebreak(weak:true)
    let abs(k,lf,primary:false)=if has(k) {
      set text(size:size,lang:if lf {"fi"}else{"en"})
      set par(justify:false,leading:2.6pt,spacing:2.6pt,first-line-indent:0pt)
      if fi {v(7mm)}
      text(size:14pt,weight:"bold",tr([Tiivistelmä],[Abstract],l:lf))
      v(26pt)
      let atitle=val("title_"+(if lf {"fi"}else{"en"}))
      let title-text=if primary or atitle=="" {title}else{atitle}
      let pp=context {
        let a=query(<met-body-start>).first(default:none)
        let e=query(<met-body-end>).first(default:none)
        if a!=none and e!=none {
          let n=e.location().page() - a.location().page() + 1
          let app=query(<met-app-start>)
          [#n #tr([sivua],[pages],l:lf)#if app.len()>0 {[#(" + ")#app.len() #if app.len()==1 {tr([liite],[appendix],l:lf)}else{tr([liitettä],[appendices],l:lf)}]}]
        }
      }
      let field(label,value)=if value not in (none,"",[],[ ]) {(label,value)}else{()}
      let data=field(tr([Tekijä(t):],[Author(s):],l:lf),names.join(", "))
      data+=field(tr([Otsikko:],[Title:],l:lf),title-text)
      if main {data+=field(tr([Sivumäärä:],[Number of Pages:],l:lf),pp)}
      data+=field(tr([Aika:],[Date:],l:lf),val("term"))
      if data.len()>0 {grid(columns:(141pt,1fr),row-gutter:3.2pt,align:left+top,..data)}
      v(14pt)
      let p=val("programme_"+(if lf {"fi"}else{"en"}))
      let more=field(tr([Tutkinto:],[Degree:],l:lf),degree)
      more+=field(tr([Tutkinto-ohjelma:],[Degree Programme:],l:lf),if primary or p=="" {val("programme")}else{p})
      more+=field(tr([Suuntautumisvaihtoehto:],[Specialisation option:],l:lf),val("major"))
      if named {more+=field(tr([Ohjaaja(t):],[Instructor(s):],l:lf),val("supervisor"))}
      if more.len()>0 {grid(columns:(141pt,1fr),row-gutter:3.2pt,align:left+top,..more)}
      v(14pt)
      line(length:100%,stroke:.5pt)
      v(15pt)
      s(k)
      let keys=if primary {meta.keywords}else{val("keys_"+(if lf {"fi"}else{"en"}))}
      if keys not in (none,"",[],[ ]) {
        v(18pt)
        grid(columns:(141pt,1fr),align:left+top,tr([Avainsanat:],[Keywords:],l:lf),keys)
      }
      v(9pt)
      line(length:100%,stroke:.5pt)
      if named and val("checked")=="yes" {
        v(9pt)
        text(size:12pt,tr([Opinnäytetyön alkuperä on tarkastettu Turnitin Originality Check -ohjelmalla.],[The originality of this thesis has been checked using Turnitin Originality Check service.],l:lf))
      }
      pagebreak(weak:true)
    }
    if fi {
      if has("abstract"){abs("abstract",true,primary:true)}else{abs("abstract-fi",true,primary:true)}
      abs("abstract-en",false)
    }else{
      if has("abstract"){abs("abstract",false,primary:true)}else{abs("abstract-en",false,primary:true)}
      abs("abstract-fi",true)
    }
    set heading(numbering:"1.1",supplement:tr([Luku],[Section]))
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set text(size:16pt,weight:"bold")
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:13pt)
    show heading:set block(width:100%,sticky:true,above:leading+18pt,below:24pt)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(below:leading)
    show heading.where(level:1):set block(above:24pt,below:24pt)
    show heading:set par(justify:false,leading:3pt,first-line-indent:0pt)
    context if main and query(heading.where(outlined:true)).len()>0 {
      if fi {v(7mm)}
      block(width:100%,above:0pt,below:16pt,text(size:12pt,weight:"bold",tr([Sisällys],[Contents])))
      show outline.entry:set outline.entry(fill:none)
      show outline.entry:set text(size:size,weight:"regular")
      show outline.entry:set block(above:0pt,below:6.5pt)
      show outline.entry.where(level:1):set block(above:11pt,below:9pt)
      outline(title:none,depth:3,indent:20pt)
      if has("appendix") {
        let starts=query(<met-app-start>)
        if starts.len()>0 {
          let start=starts.first().location().page()
          let hds=query(heading.where(level:1,outlined:false)).filter(h=>h.location().page()>=start)
          block(width:100%,above:10pt,below:10pt,[#tr([Liitteet],[Appendices]) #box(width:1fr) #counter(page).at(starts.first().location()).first()])
          for (i,h) in hds.enumerate() {
            pad(left:20pt,block(width:100%,above:0pt,below:6pt,link(h.location(),[#tr([Liite],[Appendix]) #(i+1). #h.body #box(width:1fr) #counter(page).at(h.location()).first()])))
          }
        }
      }
      pagebreak(weak:true)
    }
    if main {
      let hdr=context {
        let a=query(<met-body-start>).first(default:none)
        if a!=none {
          let pg=here().page()
          align(right,str(pg - a.location().page() + 1))
          let apps=query(<met-app-start>).map(x=>x.location().page())
          let i=apps.enumerate().filter(x=>x.last()<=pg).last(default:none)
          if i!=none {align(right,[#tr([Liite],[Appendix]) #(i.first()+1)])}
        }
      }
      set page(margin:(left:40mm,right:20mm,top:25mm,bottom:30mm),numbering:"1",header:hdr,footer:none,header-ascent:50%)
      counter(page).update(1)
      [#metadata(none) <met-body-start>]
      set figure(numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(position:bottom,separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:12pt)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show figure.caption:set par(justify:false,leading:3pt,spacing:0pt)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);align(left,p.body)}
        else {align(left,p.body);v(5pt);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"(1)")
      show quote.where(block:true):set text(size:12pt)
      show quote.where(block:true):set par(leading:3pt,spacing:3pt)
      show quote.where(block:true):set block(inset:(left:10mm))
      if has("body"){s("body")}
      if has("bibliography") {
        pagebreak(weak:true)
        heading(level:1,numbering:none,tr([Lähteet],[References]))
        render-bib(s("bibliography"),size:size,leading:3pt,entry-spacing:11pt,hanging-indent:0pt)
      }
      [#metadata(none) <met-body-end>]
      if has("appendix") {
        pagebreak(weak:true)
        set page(margin:(left:40mm,right:20mm,top:32mm,bottom:30mm),header:hdr,header-ascent:42%)
        block(width:100%,above:0pt,below:24pt,text(size:14pt,weight:"bold",tr([Liitteet],[Appendices])))
        counter(heading).update(0)
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1 {[#tr([Liite],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
        },outlined:false,supplement:tr([Liite],[Appendix]))
        show heading:set text(size:size,weight:"bold")
        show heading.where(level:1):h=>{
          context if counter(heading).get().first()>1 {pagebreak(weak:true)}
          [#metadata(none) <met-app-start>]
          h
        }
        set figure(outlined:false,numbering:"1")
        s("appendix")
      }
    }
  }
}
