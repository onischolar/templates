#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let refs()={if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt)}else{s("bib_manual")}}}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0.5in,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1",..n)})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>align(center,if it.numbering==none{it}else{upper(it)})
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt,justify:false)
  show figure.caption:set text(size:12pt)
  show figure.caption.where(kind:table):set align(left)
  set table(inset:(x:3pt,y:2pt))
  show table:set par(leading:1.8pt,spacing:0pt,first-line-indent:0pt,justify:false)
  show footnote.entry:it=>context{if not query(<jssam-table-note>).any(m=>m.value.loc==it.note.location()){it}}
  let table-with-notes(body,id,note:none)={
    counter("jssam-table-note").update(0)
    context{
      {
        show footnote:f=>{
          counter("jssam-table-note").step()
          context{
            let mark=numbering("a",counter("jssam-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<jssam-table-note>]
          }
        }
        body
      }
      if note!=none{block(above:5pt,[Note: #note])}
      for item in query(<jssam-table-note>).filter(m=>m.value.id==id){block(above:3pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({
      set par(first-line-indent:0pt)
      if p.above {p.words;block(below:7pt,sticky:true,p.captions);body}
      else {body;block(above:7pt,p.captions)}
    })
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let alt(c,title)={
    if c.func()==image{
      let a=c.at("alt",default:none)
      if a!=none and a!="" and a!=number-text(title){(a,)}else{(none,)}
    }else{
      let xs=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
      xs.map(x=>alt(x,title)).flatten()
    }
  }
  show figure.where(kind:image):f=>{
    let p=oni-parts(f)
    f
    let vals=alt(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
    let filled=vals.filter(v=>v!=none)
    if filled.len()>0{block(above:3pt,text(size:12pt,[*Alt text:* #filled.join("; ")]))}
    if vals.len()==0 or vals.any(v=>v==none){block(above:3pt,text(size:12pt)[*Alt text:* Add a distinct image description before submission.])}
  }
  let title-block()={
    block(sticky:true,below:12pt,align(center,strong(meta.title)))
  }
  let named-info()={
    if not named{return}
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      let u=unit(a)
      block(above:8pt,[#strong(a.name)#if a.at("corresponding",default:false){[ (corresponding author)]}
        #if u.len()>0{linebreak();u.join("; ")}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v) and v not in u{linebreak();v}}
      ])
    }
    if has(s("author-positions")){head([Author positions],s("author-positions"))}
    s("author-note");s("contact-details")
    if has(g("word_count")){block(above:8pt,[Word count (text): #g("word_count")])}
    if has(g("section")){block([Journal section: #g("section")])}
    head([Funding],s("funding"))
    if has(s("acknowledgements")) or has(s("preregistration")){
      heading(numbering:none)[Acknowledgments]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("preregistration")){parbreak();[*Preregistration:* #s("preregistration")]}
    }
    head([Competing interests],s("competing-interests"))
  }
  let abstract-block()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block(above:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    heading(numbering:none)[Statement of Significance]
    if has(s("statement-of-significance")){s("statement-of-significance")}
  }
  let appendices()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(above:10pt,below:8pt,sticky:true,align(center,strong([Appendix #numbering("A",n.first()). #h.body])))
      }
      s("appendix")
    }
  }
  let supporting()={
    counter(heading).update(0)
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){heading(numbering:none)[Supplementary Material];s("supplementary")}
  }
  if mode=="title-page"{
    title-block();named-info();return
  }
  if mode=="abstract"{
    title-block();abstract-block();return
  }
  if mode=="cover-letter"{
    title-block()
    if named{head([Cover letter],s("cover-letter"));head([AI use disclosure],s("ai-declaration"))}
    return
  }
  if mode=="supplement"{
    title-block();supporting();refs();return
  }
  title-block()
  if named{
    named-info()
    if mode=="complete"{pagebreak(weak:true);title-block()}
  }
  abstract-block()
  slots.body
  s("tables");s("figures")
  appendices()
  heading(numbering:none)[Data Availability Statement]
  if has(safe("data-availability")){safe("data-availability")}
  if not named{head([Preregistration],safe("preregistration"))}
  head([AI use disclosure],safe("ai-declaration"))
  if not named{head([Competing interests],safe("competing-interests"))}
  head([Ethics approval],safe("ethics-approval"))
  if has(s("supplementary")){heading(numbering:none)[Supplementary Material];[Supplementary material is supplied separately.]}
  refs()
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supporting()}
    if named and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }else if named and has(s("cover-letter")){[The cover letter is supplied separately.]}
}
