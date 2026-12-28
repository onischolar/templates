#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("export_part")
  let sans=("Calibri",)+latin-sans
  let serif=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm)
  set text(font:serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:6.3mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:1pt)
  show heading:set block(width:100%,above:26pt,below:13pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:11pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(font:sans,size:9pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,above:6pt,below:6pt,sticky:true)
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table:set text(font:sans,size:9pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  let sec(title,key,numbered:false)=if has(s(key)){heading(numbering:if numbered{"1.1."}else{none},title);s(key)}
  let fields=(
    ("abstract-purpose","Purpose."),("abstract-methodology","Methodology."),("abstract-results","Results."),
    ("abstract-contribution","The theoretical contribution."),("abstract-implications","Practical implications.")
  )
  let txt(x)=if x==none{""}else if x.func()==text{x.text}else if x.has("children"){x.children.map(txt).join()}else if x.has("body"){txt(x.body)}else{""}
  show ref:r=>{
    let e=r.element
    if e!=none and e.func()==heading and (e.level==1 and lower(txt(e.body)) in ("introduction","conclusions","conclusion") or e.level>1 and e.numbering=="1.1." and counter(heading).at(e.location()).first()==0){
      link(r.target,e.body)
    }else{r}
  }
  let check(v)=box(width:9pt,height:9pt,stroke:.5pt,align(center+horizon,if v{[×]}else{[]}))
  if mode=="ai-declaration"{
    set text(size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:10pt)
    align(center,strong[Declaration of AI or AI-Assisted Tools Usage in Manuscript Preparation])
    [*Title of Manuscript:* #meta.title]
    parbreak()
    [*Authors:* #au.map(a=>a.name).join(", ")]
    parbreak()
    [The authors declare the use of artificial intelligence (AI) or AI-assisted tools during manuscript preparation. The purposes of employing these tools are as follows (select relevant points):]
    block(width:100%,above:10pt,below:8pt,[#check(meta.at("ai_language",default:false)) Language check and correction])
    block(width:100%,above:6pt,below:8pt,[#check(meta.at("ai_editing",default:false)) Editing and formatting])
    block(width:100%,above:6pt,below:8pt,[#check(meta.at("ai_figures",default:false)) Figure generation])
    block(width:100%,above:6pt,below:8pt,[#check(has(g("ai_other")) or has(s("ai-declaration"))) Other: #g("ai_other") #s("ai-declaration")])
    [We confirm that the use of AI or AI-assisted tools complies with the ethical standards of our institution(s) and the journal. We acknowledge that responsibility for the final content and conclusions rests entirely with the authors.]
    v(30pt)
    [Signature of the corresponding author (on behalf of all authors)]
    v(25pt)
    line(length:65mm)
    h(12mm)
    [Date: #g("signature_date")]
    if not has(g("signature_date")){line(length:35mm)}
  }else{
    block(width:100%,sticky:true,below:17pt,text(font:sans,size:15pt,weight:"bold",meta.title))
    if au.len()>0{
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:4pt)
      for a in au{
        block(width:100%,strong(a.name))
        if has(a.at("affiliation",default:"")){block(width:100%,a.affiliation)}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
        if has(a.at("email",default:"")){block(width:100%,a.email)}
      }
    }
    {
      set text(font:sans,size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
      if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
        block(width:100%,above:13pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[Abstract]))
        s("abstract")
        for (k,l) in fields {if has(s(k)){parbreak();[#strong(l) #s(k)]}}
      }
      if meta.keywords_list.len()>0 {
        block(width:100%,above:13pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[Key words]))
        strong(meta.keywords_list.join(", "))
      }
    }
    if has(s("introduction")){
      heading(numbering:none,[Introduction])
      s("introduction")
      counter(heading).update(0)
    }
    {
      show heading.where(level:1):h=>{
        let name=lower(txt(h.body))
        if name in ("introduction","conclusion","conclusions"){
          block(width:100%,sticky:true,above:26pt,below:13pt,text(font:sans,size:12pt,weight:"bold",h.body))
          if name=="introduction"{counter(heading).update(0)}
        }else{h}
      }
      show heading.where(level:2):h=>context {
        if counter(heading).at(h.location()).first()==0 {
          block(width:100%,sticky:true,above:26pt,below:13pt,text(font:sans,size:11pt,style:"italic",weight:"bold",h.body))
        }else{h}
      }
      show heading.where(level:3):h=>context {
        if counter(heading).at(h.location()).first()==0 {
          block(width:100%,sticky:true,above:26pt,below:13pt,text(font:sans,size:11pt,style:"italic",h.body))
        }else{h}
      }
      show heading.where(level:4):h=>context {
        if counter(heading).at(h.location()).first()==0 {
          block(width:100%,sticky:true,above:26pt,below:13pt,text(font:sans,size:11pt,style:"italic",h.body))
        }else{h}
      }
      s("body")
    }
    sec([Conclusions],"conclusion")
    if named{sec([Acknowledgements],"acknowledgements");sec([Funding],"funding");sec([Author contributions],"author-contributions")}
    sec([Conflict of interest],"competing-interests")
    sec([Data availability],"data-availability")
    if named and (has(s("ai-declaration")) or has(g("ai_other")) or meta.at("ai_language",default:false) or meta.at("ai_editing",default:false) or meta.at("ai_figures",default:false)){
      block(width:100%,above:13pt,below:13pt,[The AI usage declaration is supplied separately. Select AI declaration under Export part to export the completed form.])
    }
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0 {
      heading(numbering:none,text(size:11pt,[Literature]))
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:9pt)
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging",hanging-indent:0pt,leading:3pt,entry-spacing:9pt)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
      show figure.where(kind:image):set figure(numbering:nr)
      show figure.where(kind:table):set figure(numbering:nr)
      set math.equation(numbering:n=>[(#nr(n))])
      s("appendix")
    }
  }
}
