#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let es=m("lang_code",d:"en")=="es"
  let tr(a,b)=if es{a}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2cm,numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:tr("es","en"))
  set par(justify:false,first-line-indent:(amount:0.8cm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:23pt,below:15.6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,align(center,h.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show: oni-figures
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let contact()=if not blind and (has(m("corresponding_author")) or has(m("corresponding_address")) or has(m("corresponding_email")) or has(m("corresponding_phone"))){
    set par(first-line-indent:0pt)
    block(width:100%,strong(tr([Correspondencia],[Correspondence])))
    for (key,label) in (("corresponding_author",tr([Autor/a],[Author])),("corresponding_address",tr([Domicilio],[Address])),("corresponding_email",tr([Correo electrónico],[Email])),("corresponding_phone",tr([Teléfono],[Phone]))){
      if has(m(key)){block(width:100%)[#label: #m(key)]}
    }
  }
  let identities()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%)[#a.name#if m("corresponding_author")==a.name{text("*")}]
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
  }
  let art(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let kind=f.kind
    pdf.artifact([#metadata((kind:kind,label:label,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<end-art>])
    if mode=="main"{block(width:100%)[#f.supplement #label. #data.title — #tr([Véase al final del manuscrito.],[See at the end of the manuscript.])]}
  }
  let capture(c)={
    show figure.where(kind:table).or(figure.where(kind:image)):art
    show table:t=>pdf.artifact([#metadata((kind:table,label:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<end-art>#block(width:100%,tr([La tabla aparece al final del manuscrito.],[The table appears at the end of the manuscript.]))])
    c
  }
  let cap(p)=if has(p.title) or has(p.label){block(width:100%,sticky:true,above:6pt,below:6pt,{
    set par(first-line-indent:0pt)
    if has(p.supplement){strong([#p.supplement #p.label.])}
    if has(p.title){[ #p.title]}
    if has(p.translated){linebreak();p.translated}
  })}
  let replay()=context{
    let items=query(<end-art>).map(x=>x.value)
    if items.len()>0{
      pagebreak(weak:true)
      heading(tr([Leyendas de figuras y tablas],[Figure and table captions]))
      for p in items{
        cap(p)
        if has(p.note){block(width:100%,p.note)}
      }
      for p in items{
        pagebreak(weak:true)
        if p.kind==table{cap(p);p.body}else{align(center,p.body);cap(p)}
        if has(p.footnotes){p.footnotes}
      }
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    pagebreak(weak:true)
    heading(tr([Referencias],[References]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);context block(width:100%,align(center,[#tr([Anexo],[Appendix]) #counter(heading).display("A") #it.body]))}
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>numbering("[A.1]",calc.max(1,counter(heading).get().first()),n))
    s("appendix")
  }
  let body()={
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("figures")
    s("tables")
  }

  set math.equation(numbering:"[1]")
  set table(stroke:none)
  show table.cell:set text(weight:"regular")
    set table(stroke:(x,y)=>if y==0{(top:0.5pt,bottom:0.5pt)}else{none})
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let type-name=if m("article_type")=="review"{[Review]}else if m("article_type")=="short"{[Short communication]}else{[Original article]}
  let front()={
    set par(first-line-indent:0pt)
    block(width:100%,sticky:true,above:5pt,below:10pt,strong(meta.title))
    if has(m("short_title")){block(width:100%)[Running head: #m("short_title")]}
    block(width:100%)[Article type: #type-name]
    identities()
    contact()
    if has(m("word_count")){block(width:100%)[Word count: #m("word_count")]}
  }
  if mode=="cover"{
    front()
    if not blind{
      field([Cover letter],s("cover-letter"))
      field([Originality statement],s("originality-statement"))
      field([Conflict of interest],safe("conflict-of-interest"))
      field([Suggested reviewers],s("suggested-reviewers"))
      field([Opposed reviewers],s("opposed-reviewers"))
      field([AI use declaration],safe("ai-disclosure"))
      if has(m("corresponding_author")){
        v(24pt)
        block(width:45%,line(length:100%,stroke:0.6pt))
        block(width:100%)[#m("corresponding_author")]
      }
    }else{
      field([Conflict of interest],safe("conflict-of-interest"))
      field([AI use declaration],safe("ai-disclosure"))
    }
  }else if mode=="supplement"{
    front()
    show figure.where(kind:table):set figure(numbering:"S1")
    show figure.where(kind:image):set figure(numbering:"S1")
    set math.equation(numbering:"[S1]")
    s("supplementary")
  }else{
    set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:5pt) if m("line_numbers",d:true)
    front()
    let a=(s("abstract"),s("abstract-en")).filter(has).join([ ])
    if has(a) or meta.keywords_list.len()>0{
      pagebreak(weak:true)
      field([Abstract],a)
      if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
    }
    if has(s("body")) or has(s("figures")) or has(s("tables")){pagebreak(weak:true);capture(body())}
    if not blind{
      field([Authors' contributions],s("author-contributions"))
      field([Funding],if has(s("funding")){s("funding")}else if m("no_funding",d:false){[No external or internal funding was received.]})
      field([Acknowledgments],s("acknowledgements"))
    }
    field([AI use declaration],safe("ai-disclosure"))
    refs()
    replay()
    appendix()
    if has(s("supplementary")){block(width:100%)[Supporting information is included in the Supporting information export.]}
    if not blind and (has(s("cover-letter")) or has(s("originality-statement")) or has(s("suggested-reviewers")) or has(s("opposed-reviewers")) or has(s("conflict-of-interest"))){block(width:100%)[Cover letter and declarations are available in the Cover letter export.]}
  }
}
