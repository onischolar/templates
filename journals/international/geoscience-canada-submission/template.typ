#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  let lang=m("lang",default:"en-CA").split("-").first()
  let tr(en,fr)=if lang=="fr"{fr}else{en}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=if mode=="manuscript"{15.6pt}else{8.7pt}
  set par(justify:false,leading:lead,spacing:lead)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="manuscript" and m("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,above:lead+5pt,below:lead,sticky:true,upper(h.body))
  show heading:set block(width:100%,above:lead+5pt,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tableau]))
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:latin-sans,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    if has(title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
    if not blind and has(s("author-note")){s("author-note");parbreak()}
  }
  let abstracts()={
    let en=(if lang!="fr"{s("abstract")}else{none},s("abstract-en")).filter(has).dedup().join(parbreak())
    let fr=(if lang=="fr"{s("abstract")}else{none},s("abstract-fr")).filter(has).dedup().join(parbreak())
    if lang=="fr"{field([Sommaire],fr);field([Summary],en)}
    else{field([Summary],en);field([Sommaire],fr)}
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong(tr([Keywords:],[Mots-clés :])) #ks.join(", ")])}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Appendix],[Annexe]))
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[#tr([Appendix],[Annexe]) #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<gc-art>])
      if not source-only{
        block(width:100%,if f.kind==table{if mode=="manuscript"{tr([\[#f.supplement #n is included after References.\]],[\[#f.supplement #n figure après les Références.\]])}else{tr([\[#f.supplement #n is included in the separate Tables export.\]],[\[#f.supplement #n figure dans le fichier de tableaux séparé.\]])}}else{if mode=="manuscript"{tr([\[#f.supplement #n is included after References.\]],[\[#f.supplement #n figure après les Références.\]])}else{tr([\[#f.supplement #n is included in the separate Figures export.\]],[\[#f.supplement #n figure dans le fichier d’illustrations séparé.\]])}})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<gc-art>#if not source-only{block(width:100%,if mode=="manuscript"{tr([\[This table is included after References.\]],[\[Ce tableau figure après les Références.\]])}else{tr([\[This table is included in the separate Tables export.\]],[\[Ce tableau figure dans le fichier de tableaux séparé.\]])})}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gc-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if (mode not in ("tables","figures") or not query(<gc-source-note>).any(m=>m.value==e.note.location())) and not query(<gc-omitted-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false,labels-only:false)=context{
    for (i,item) in query(<gc-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,if labels-only{strong(item.num)}else{[#strong(item.num). #item.title]})}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);cap}
      if not labels-only and has(item.translated){block(width:100%,item.translated)}
      if not (legends and mode=="manuscript"){
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let source()={s("body");s("figures");s("tables");appendix()}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title-page()
    replay(if mode=="tables"{table}else{image})
    capture({abstracts();source()},source-only:true)
  }else{
    title-page()
    if mode=="complete"{abstracts()}else{capture(abstracts())}
    if mode=="complete"{s("body");s("figures");s("tables");appendix()}
    else{
      show footnote:f=>context{
        pdf.artifact([#metadata(f.location())<gc-omitted-note>])
        tr([\[This footnote is not permitted in the main text. It is preserved in the Complete copy.\]],[\[Cette note n’est pas autorisée dans le texte principal. Elle est conservée dans le manuscrit complet.\]])
      }
      capture({s("body");s("figures");s("tables");appendix()})
    }
    if not blind{
      field(upper(tr([Acknowledgements],[Remerciements])),s("acknowledgements"))
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,tr([References],[Références]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:6mm)}
      else{s("bib_manual")}
    }
    if mode in ("manuscript","accepted"){
      context if query(<gc-art>).any(v=>v.value.kind==image){
        heading(numbering:none,tr([Figure captions],[Légendes des figures]))
        replay(image,legends:true)
      }
      context if query(<gc-art>).any(v=>v.value.kind==table){
        pagebreak(weak:true)
        heading(numbering:none,tr([Table captions],[Légendes des tableaux]))
        replay(table,legends:true)
      }
      if mode=="manuscript"{
        context if query(<gc-art>).any(v=>v.value.kind==image){pagebreak(weak:true);replay(image,labels-only:true)}
        context if query(<gc-art>).any(v=>v.value.kind==table){pagebreak(weak:true);replay(table,labels-only:true)}
      }
    }
  }
}
