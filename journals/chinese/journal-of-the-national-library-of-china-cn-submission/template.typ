#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let funded=not meta.is_blind and has(get("funding"))
  let entries=slots.at("bib_entries",default:())
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1")
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  set footnote(numbering:n=>{
    let i=n - if funded{1}else{0}
    if i<=0{"*"}else if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:10pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row([#meta.title#if funded{footnote(numbering:n=>"*")[#get("funding")]}],fs:20pt,face:zh-strong,weight:"bold")
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:14pt)}
  let counts(english:false)=context{
    let nf=query(figure.where(kind:image)).len()
    let nt=query(figure.where(kind:table)).len()
    let nr=if has(get("reference_count")){get("reference_count")}else{entries.len()}
    if english{
      if nf>0{[ #nf #if nf==1{[fig.]}else{[figs.]}]}
      if nt>0{[ #nt #if nt==1{[table.]}else{[tables.]}]}
      if str(nr)!="0"{[ #nr #if str(nr)=="1"{[ref.]}else{[refs.]}]}
    }else{
      if nf>0{[ 图#nf。]}
      if nt>0{[ 表#nt。]}
      if str(nr)!="0"{[ 参考文献#nr。]}
    }
  }
  if has(slot("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要] #slot("abstract")#counts()],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词] #meta.keywords_list.join("　")],fs:11pt)}
  if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,weight:"bold")}
  let english-names=authors.filter(a=>has(a.at("name_en",default:"")))
  if english-names.len()>0{row(english-names.map(a=>a.name_en).join(", "),face:latin-serif)}
  if has(slot("abstract-en")){row([#strong[Abstract] #slot("abstract-en")#counts(english:true)],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if has(slot("bib_manual")) or entries.len()>0{
    heading(numbering:none)[参考文献]
    set text(size:10.5pt)
    if has(slot("bib_manual")){slot("bib_manual")}
    // The journal displays the ordinary sequence number without brackets.
    if entries.len()>0{
      let bare=entries.enumerate().map(((i,e))=>e+(label:[#(i+1)]))
      oni-bib-default(mode:"grid",entries:bare,leading:5pt,entry-spacing:5pt)
    }
  }
  if authors.len()>0{
    if has(get("author_bio")){row([（#get("author_bio")）],fs:10.5pt)}
    else{
      let bios=authors.map(a=>{
        let au=a.affiliation_list.map(u=>u.name).filter(has)
        [#a.name#if au.len()>0{[　#au.join("；")]}]
      })
      row([（#bios.join([；])）],fs:10.5pt)
    }
    if has(get("contact")){row([联系方式：#get("contact")],fs:10.5pt)}
  }
}
