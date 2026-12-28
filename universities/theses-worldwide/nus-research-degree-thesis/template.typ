#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let title=meta.title
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let lng=str(get("lang",d:"en")).split("-").first()
  let locale=if lng in ("zh","ja","ms"){lng}else{"en"}
  let tr(en,zh,ja,ms)=if locale=="zh"{zh}else if locale=="ja"{ja}else if locale=="ms"{ms}else{en}
  let degree=if get("degree",d:"Doctor of Philosophy")=="Other"{get("degree_other")}else{get("degree",d:"Doctor of Philosophy")}
  let yr=get("year")
  let dept=get("department")
  let qual=get("qualification")
  let stage=get("submission",d:"exam")
  let final=stage=="final" and named
  let cover=get("print_cover",d:"no")=="yes"
  let font=if get("body_font",d:"serif")=="sans"{if locale in ("zh","ja"){zh-sans}else{latin-sans}}else{if locale in ("zh","ja"){zh-serif}else{latin-serif}}
  let n=if str(get("body_size",d:"12"))=="11"{11pt}else{12pt}
  let full=filled(slot("body")) or filled(slot("abstract")) or filled(slot("abstract_en")) or filled(slot("bibliography")) or filled(slot("appendix"))
  let have=full or filled(candidate)
  let ju=get("text_alignment",d:"justify")=="justify"
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[#tr([Continued],[续表],[続き],[Sambungan])]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Research Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1.5in,right:1.5in,top:1in,bottom:1in),header:none,footer:none,numbering:none,footer-descent:19pt)
  set text(font:font,size:n,top-edge:n,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,justify:false,leading:n*1.3,spacing:n*1.3)
  let center-text(b,size:16pt,weight:"bold",style:"normal",lang:"en")=align(center,text(size:size,top-edge:size,weight:weight,style:style,lang:lang,b))
  if cover and have{
    v(13mm)
    center-text(upper(title),lang:locale)
    v(1fr)
    if filled(candidate){center-text(upper(candidate))}
    v(1fr)
    center-text([NATIONAL UNIVERSITY OF SINGAPORE])
    if filled(yr){center-text(str(yr))}
    v(18mm)
    pagebreak(weak:true)
  }
  v(10mm)
  center-text(upper(title),lang:locale)
  if filled(get("english_title")) and locale!="en"{center-text(upper(get("english_title")),size:14pt)}
  v(1fr)
  if filled(candidate){center-text(upper(candidate))}
  if named and filled(qual){center-text([(#qual)],size:14pt,weight:"regular",style:"italic")}
  v(1fr)
  center-text([A THESIS SUBMITTED])
  if filled(degree){center-text([FOR THE DEGREE OF #upper(degree)])}
  if filled(dept){center-text(upper(dept))}
  center-text([NATIONAL UNIVERSITY OF SINGAPORE])
  v(6mm)
  if filled(yr){center-text(str(yr))}
  if final{
    let sup=get("supervisor")
    let co=get("co_supervisor")
    let intr=get("internal_examiner")
    let ext=get("external_examiner")
    if filled(sup) or filled(co){
      v(7mm)
      set par(leading:3pt,spacing:3pt)
      center-text(if filled(co){[Advisors:]}else{[Advisor:]},size:11pt,weight:"regular")
      if filled(sup){center-text([#sup#if filled(co){[, Main Advisor]}],size:11pt,weight:"regular")}
      if filled(co){center-text([#co, Co-Advisor],size:11pt,weight:"regular")}
    }
    if filled(intr) or filled(ext){
      v(4mm)
      set par(leading:3pt,spacing:3pt)
      center-text([Examiners:],size:11pt,weight:"regular")
      if filled(intr){center-text(intr,size:11pt,weight:"regular")}
      if filled(ext){center-text(ext,size:11pt,weight:"regular")}
    }
  }else{v(10mm)}
  v(10mm)
  if have{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,numbering("i",here().page() - if cover{2}else{1})))
    counter(page).update(1)
    set par(first-line-indent:0pt,justify:ju,leading:n*1.3,spacing:n*1.3)
    set heading(numbering:none)
    show heading:set text(size:n,top-edge:n,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:n,below:n,sticky:true)
    if filled(candidate){
      v(6mm)
      align(center,heading(numbering:none,outlined:false,[DECLARATION]))
      v(10mm)
      if filled(slot("declaration")){slot("declaration")}else{
        [I declare that I wrote this thesis as my original work. All sources of information used in this thesis are duly acknowledged.]
        parbreak()
        [This thesis has not previously been submitted for a degree at any university.]
      }
      v(16mm)
      align(right,block(width:54mm,{
        align(center,line(length:100%,stroke:.5pt))
        align(center,candidate)
        align(center,[Name])
        v(6mm)
        align(center,line(length:100%,stroke:.5pt))
        if filled(get("sign_date")){align(center,get("sign_date"))}
        align(center,[Date])
      }))
    }
    set text(lang:locale)
    let front(b,content,listed:true,center-title:true)={
      pagebreak(weak:true)
      {
        show heading.where(level:1):set align(if center-title{center}else{left})
        heading(numbering:none,outlined:listed,b)
      }
      content
    }
    if named and filled(slot("acknowledgements")){
      front(tr([Acknowledgements],[致谢],[謝辞],[Penghargaan]),slot("acknowledgements"))
    }
    if full{
      front(tr([Table of Contents],[目录],[目次],[Isi Kandungan]),{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        outline(title:none,depth:4,target:heading.where(outlined:true))
      },listed:false,center-title:false)
    }
    if filled(slot("abstract")){
      front(tr([Summary],[摘要],[要旨],[Ringkasan]),slot("abstract"))
    }
    if locale!="en" and filled(slot("abstract_en")){
      {
        set text(lang:"en",font:if get("body_font",d:"serif")=="sans"{latin-sans}else{latin-serif})
        front([Summary (English)],slot("abstract_en"))
      }
    }
    context{
      if query(figure.where(kind:table)).len()>0{
        front(tr([List of Tables],[表目录],[表目次],[Senarai Jadual]),{
          set par(first-line-indent:0pt,leading:0pt,spacing:n,justify:false)
          outline(title:none,target:figure.where(kind:table))
        },center-title:false)
      }
      if query(figure.where(kind:image)).len()>0{
        front(tr([List of Figures],[图目录],[図目次],[Senarai Gambar]),{
          set par(first-line-indent:0pt,leading:0pt,spacing:n,justify:false)
          outline(title:none,target:figure.where(kind:image))
        },center-title:false)
      }
    }
    if filled(slot("illustrations")){front(tr([List of Illustrations],[插图目录],[挿図目次],[Senarai Ilustrasi]),slot("illustrations"),center-title:false)}
    if filled(slot("symbols")){front(tr([List of Symbols],[符号表],[記号一覧],[Senarai Simbol]),slot("symbols"),center-title:false)}
    if filled(slot("abbreviations")){front(tr([List of Abbreviations],[缩略语表],[略語一覧],[Senarai Singkatan]),slot("abbreviations"),center-title:false)}
    if full{
      counter(page).update(0)
      pagebreak(weak:true)
    }
  }
  set page(numbering:if full{"1"}else{none},footer:if full{context align(center,counter(page).display("1"))}else{none})
  set text(font:font,size:n,top-edge:n,bottom-edge:0pt,lang:locale)
  set par(first-line-indent:0pt,justify:ju,leading:n*1.3,spacing:2*n)
  set heading(numbering:none)
  show heading:set text(size:n,top-edge:n,weight:"bold")
  show heading:set block(above:3*n,below:n,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(numbering:m=>[#counter(heading).get().first().#m],gap:7pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  show figure.caption:set text(size:n)
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set math.equation(numbering:m=>[(#counter(heading).get().first().#m)])
  show footnote.entry:set text(size:n - 2pt,top-edge:n - 2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  let reset()={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>{
      reset()
      align(left,[#counter(heading).display("1") #h(.5em) #it.body])
    }
    slot("body")
  }
  if filled(slot("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Bibliography],[参考文献],[参考文献],[Bibliografi]))
    render-bib(slot("bibliography"),hanging-indent:18pt)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[附录],[付録],[Lampiran]))
    set figure(numbering:m=>[#counter(heading).display("A").#m])
    set math.equation(numbering:m=>[(#counter(heading).display("A").#m)])
    show heading.where(level:1):it=>{
      reset()
      align(left,[#tr([Appendix],[附录],[付録],[Lampiran]) #counter(heading).display("A") #h(.5em) #it.body])
    }
    slot("appendix")
  }
}
