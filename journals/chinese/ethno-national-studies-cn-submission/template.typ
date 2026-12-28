#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=11.5pt
  let pitch=18pt
  let lead=pitch - size
  let width=486pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.24*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  let star-note=if not blind and g("funding")!=""{g("funding")}else{[]}
  let hasstar=star-note not in (none,[], "")
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:10.5pt)[#counter(page).display()])
  let head=context {
    let title=if g("short_title")!=""{g("short_title")}else{meta.title}
    if measure(text(size:10pt,title)).width<=width{
      align(right,text(size:9pt,font:face,title))
      v(3pt)
      line(length:100%,stroke:.35pt)
    }
  }
  set page(width:210mm,height:297mm,margin:(inside:54.6pt,outside:54.6pt,top:50pt,bottom:60pt),header:head,header-ascent:18pt,numbering:none,footer:folio,footer-descent:12pt,binding:left)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let hnum(..n)={
    let a=n.pos()
    let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:if h.level==1{pitch}else{lead},below:if h.level==1{pitch}else{lead},sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:zh-serif,weight:"bold",size:if h.level==1{14pt}else{size},[#n#h.body])))
    })
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(gap:5pt,indent:0pt,clearance:12pt,separator:line(length:96pt,stroke:.4pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=numbering(e.note.numbering,..counter(footnote).at(e.note.location()))
    set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:5pt,spacing:5pt,justify:true)
    block(breakable:true,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.6em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  let double-rule=block(width:100%,above:0pt,below:0pt,stack(dir:ttb,spacing:1.4pt,line(length:100%,stroke:.4pt),line(length:100%,stroke:.4pt)))
  let front(mark:[],measuring:false)={
    v(80pt)
    row([#meta.title#if g("subtitle")==""{mark}],fs:21pt,font:zh-sans,where:center,gap:0pt)
    if g("subtitle")!=""{v(10pt);row([——#g("subtitle")#mark],fs:15pt,font:face,where:center,gap:0pt)}
    if authors.len()>0{v(18pt);row(authors.map(a=>a.name).join("　"),fs:13pt,font:zh-kai,where:center,gap:0pt)}
    let bio=if blind{[]}else if g("author_bio")!=""{g("author_bio")}else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("、")]}]).join("；")}
    if has("abstract") or meta.keywords_list.len()>0 or bio not in (none,[],""){
      v(27pt)
      pad(x:24pt,{
        double-rule
        v(5pt)
        set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
        set par(leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true),justify:true)
        if has("abstract"){if measuring{flatten(s("abstract"))}else{notes(s("abstract"))}}
        if meta.keywords_list.len()>0{parbreak();[关键词：#meta.keywords_list.join("　")]}
        if bio not in (none,[],""){parbreak();[作者#bio]}
        v(5pt)
        double-rule
      })
      v(20pt)
    }else{v(pitch)}
  }
  let mark=if hasstar{footnote(numbering:_=>"*",star-note)}else{[]}
  front(mark:mark)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:.35pt)
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=width
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("ens-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      args.insert("stroke",.35pt)
      let raw-align=args.at("align",default:(auto,)*t.columns.len())
      args.insert("align",(i,j)=>{
        if head.func()==table.header and j==1{center+top}
        else{
          let a=if raw-align in (auto,left,right,center,left+top,right+top,center+top){raw-align}else{raw-align.at(i,default:auto)}
          if a==auto{left+top}else if a in (left,right,center){a+top}else{a}
        }
      })
      if same{args.insert("columns",(1fr,)*t.columns.len())}
      let title=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,fill:none,context{
        let pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let next=pos.page>first.page
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:9pt)[续表 #no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,..head.children),..cells.slice(1))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        newt
        bits.slice(1).join()
      })
      content
    }
  }

  context{
    // Native footnotes must not be left before their in-text marker when a
    // dense first paragraph follows a tall title/abstract block. Reserve
    // its measurable space, but let a genuinely long note span pages.
    let items=s("body").fields().at("children",default:(s("body"),))
    let k=items.position(el=>el.func()==footnote)
    let start=if k==none{0}else{items.slice(0,k).enumerate().filter(((i,el))=>el.func()==parbreak).map(((i,el))=>i+1).at(-1,default:0)}
    let after=if k==none{none}else{items.slice(k).position(el=>el.func()==parbreak)}
    let stop=if after==none{items.len()}else{k+after}
    let first=if k==none{()}else{items.slice(start,stop)}
    let titles=items.slice(0,start).filter(el=>el.func()==heading).map(el=>if el.fields().at("depth",default:1)==1{50pt}else{size+2*lead}).sum(default:0pt)
    let note-items=first.filter(el=>el.func()==footnote)
    if k != none and k < 80 and note-items.len() > 0{
      let nh=measure(block(width:width,{
        set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        for el in note-items{block(above:5pt,flatten(el.body))}
      }),width:width).height
      let longest=calc.max(..note-items.map(el=>measure(block(width:width,{
        set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        flatten(el.body)
      }),width:width).height))
      let sh=if hasstar{measure(block(width:width,text(size:9pt,star-note)),width:width).height}else{0pt}
      let bh=measure(block(width:width,first.filter(el=>el.func()!=footnote and repr(el.func())!="context").join()),width:width).height
      let needed=titles+bh+nh+sh+18pt
      let fheight=measure(block(width:width,front(measuring:true)),width:width).height
      let remain=297mm - 50pt - 60pt - fheight
      if longest < 0.25*(297mm - 50pt - 60pt) and nh < 0.55*(297mm - 50pt - 60pt) and needed > remain{pagebreak(weak:true)}
    }
  }
  notes(s("body"))
  if has("appendix"){
    let appendix-content = s("appendix")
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
        notes(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind{
    if has("acknowledgements"){notes(s("acknowledgements"))}
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    if g("title_en")!=""{row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:pitch)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){row(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,where:center,gap:lead)}
    if has("abstract-en"){row([#strong[Abstract: ]#notes(s("abstract-en"))],font:latin-serif,gap:lead)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:lead)}
  }
}
