#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let table-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==table-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own + 1).filter(it=>it.numbering==table-note-number).len()}
    ("*","†","‡","§","¶").at(calc.rem(k - 1,5))*calc.ceil(k/5)
  }
  show table:set footnote(numbering:table-note-number)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,strong(m("title")))}
    let other=if lang=="en"{m("title_es")}else{m("title_en")}
    if has(other) and other!=m("title"){block(width:100%,sticky:true,other)}
  }
  let titlepage()={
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
        if has(a.at("email",default:"")){block(width:100%)[#a.email]}
      }
    }
    if not blind{
      if has(m("corresponding_name")){block(width:100%)[#strong(tr([Correspondencia:],[Correspondence:])) #m("corresponding_name")]}
      if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
      field(tr([Fuentes de apoyo],[Sources of support]),s("funding"))
    }
    if has(m("text_word_count")){block(width:100%)[#tr([Palabras del texto:],[Text word count:]) #m("text_word_count")]}
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let abstracts()={
    set par(first-line-indent:0pt)
    let es=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let enkeys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup().join(" - ")}else{m("keywords_en_list",default:()).join(" - ")}
    let eskeys=if lang=="es"{(m("keywords_list",default:()).join(" - "),m("keywords_es")).filter(has).dedup().join(" - ")}else{m("keywords_es")}
    let esp()={
      field([Resumen],if has(es){text(lang:"es",es)})
      if has(eskeys){block(width:100%)[#strong[Palabras clave:] #eskeys]}
    }
    let eng()={
      field([Abstract],if has(en){text(lang:"en",en)})
      if has(enkeys){block(width:100%)[#strong[Key words:] #enkeys]}
    }
    if lang=="en"{eng();esp()}else{esp();eng()}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#tr([Apéndice],[Appendix]) #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rac-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rac-art>])
    show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rac-source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<rac-source-note>).any(x=>x.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<rac-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#strong(item.num) #item.title])
      if kind==table{set footnote(numbering:table-note-number);cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{titles();appendix();if not blind{field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))}}
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    titles()
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("tables");s("figures");appendix()})
  }else{
    titlepage()
    if has(s("abstract")) or has(s("abstract-es")) or has(s("abstract-en")) or has(s("body")) or has(s("bibliography")){
      pagebreak(weak:true)
      abstracts()
      if has(s("body")){pagebreak(weak:true);s("body")}
      field(tr([Conclusiones],[Conclusions]),s("conclusions"))
      field(tr([Declaración de conflicto de intereses],[Declaration of conflict of interest]),if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
      if not blind{
        field(tr([Financiamiento],[Funding]),s("funding"))
        field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))
      }
      s("tables")
      s("figures")
      if has(s("bibliography")){
        heading(numbering:none,tr([Bibliografía],[References]))
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
      }
      appendix()
    }
  }
}
