#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show footnote.entry:_=>[]
  set footnote.entry(separator:none)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=17pt
  let lead=pitch - size
  let width=160mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.25*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer-descent:10mm,numbering:"1")
  set page(..frame)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  show footnote:n=>context{
    let i=query(selector(<cjjc-note>).before(here(),inclusive:false)).len()+1
    [#metadata(flatten(n.body))<cjjc-note>#super(link(label("cjjc-note-"+str(i)),str(i)))]
  }
  let en-order=g("language_order")=="en"
  let lab(c)=block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-sans,size:size,c))
  let people=authors.map(a=>{
    let u=a.affiliation_list.map(v=>v.name).dedup()
    [#a.name#if u.len()>0{[，#u.join("、")]}#if a.at("email",default:"") not in (none,""){[。电子邮箱：#a.email]}]
  }).join("；")
  let front-zh={
    row([#text(font:zh-sans,size:15pt)[#meta.title]#if g("subtitle")!=""{text(font:zh-sans,size:12pt,[：#g("subtitle")])}],fs:15pt,gap:9pt)
    if authors.len()>0{row(authors.map(a=>a.name).join("　"),font:zh-sans,gap:8pt)}
    if has("abstract"){lab([摘要]);row(s("abstract"),indent:2em,gap:0pt)}
    if meta.keywords_list.len()>0{lab([关键词]);row(meta.keywords_list.join("、"),indent:2em,gap:0pt)}
    if authors.len()>0{
      if g("author_bio")!="" or people not in (none,[], ""){lab([作者简介]);row(if g("author_bio")!=""{g("author_bio")}else{people},indent:2em,gap:0pt)}
      if g("funding")!=""{row(g("funding"),indent:2em,gap:lead)}
    }
  }
  let front-en={
    if g("title_en")!=""{
      row([#text(font:latin-serif,size:15pt,weight:"bold",g("title_en"))#if g("subtitle_en")!=""{text(font:latin-serif,size:12pt,[: #g("subtitle_en")])}],fs:15pt,font:latin-serif,gap:9pt)
    }
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
      row(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join("  "),font:latin-serif,gap:8pt)
    }
    if has("abstract-en"){
      block(sticky:true,row([Abstract],font:latin-serif,weight:"bold",gap:lead))
      row(s("abstract-en"),font:latin-serif,indent:2em,gap:0pt)
    }
    if meta.keywords_en_list.len()>0{
      block(sticky:true,row([Keywords],font:latin-serif,weight:"bold",gap:lead))
      row(meta.keywords_en_list.join(", "),font:latin-serif,indent:2em,gap:0pt)
    }
    if not blind and g("author_bio_en")!=""{block(sticky:true,row([Author information],font:latin-serif,weight:"bold"));row(g("author_bio_en"),font:latin-serif)}
  }
  if en-order{front-en;front-zh}else{front-zh;front-en}
  if g("book_info")!=""{lab([书籍信息]);row(g("book_info"),indent:2em)}
  if g("interview_bio")!=""{lab([被访谈者学术简介]);row(g("interview_bio"),indent:2em)}
  let nfmt(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[#circ(n)]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      text(font:if h.level==1{zh-sans}else{face},size:if h.level==1{12pt}else{size},weight:"regular",[#n#h.body])
    })
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[：])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:10.5pt,font:zh-sans)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.45pt}else{none}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=width
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("cjjc-table-start-"+str(no))
      show table.cell:c=>context{
        let head=c.y==0
        let here-pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here-pos.page>first.page
        let label=block(width:tw,above:0pt,below:3pt,align(left,text(size:9pt)[续表 #no]))
        let extra=if continued{measure(label,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
      content
    }
  }

  show quote.where(block:true):q=>block(width:100%,above:pitch,below:pitch,pad(left:2em,{set text(font:zh-kai,size:size);set par(first-line-indent:0pt,leading:lead,spacing:lead);[#h(2em,weak:false)#q.body]}))
  s("body")
  if has("appendix"){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  context{
    let notes=query(<cjjc-note>)
    if notes.len()>0{
      block(sticky:true,row([注释],fs:9pt,font:zh-sans,weight:"bold"))
      for (i,n) in notes.enumerate(){
        block(width:100%,above:3pt,below:3pt,breakable:true,{
          set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
          set par(first-line-indent:0pt,hanging-indent:0pt,leading:4pt,spacing:4pt,justify:true)
          [#link(n.location(),str(i+1))#h(.5em)#n.value#label("cjjc-note-"+str(i+1))]
        })
      }
    }
  }
  if has("bibliography") or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:9pt,font:zh-sans,weight:"bold"))
    let manual=slots.at("bib_manual", default: none)
    set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
    if manual not in (none,[],[ ]){render-bib(manual,size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)}
    let entries=slots.bib_entries.sorted(key:e=>e.order)
    let numeric=slots.bib_entries.any(e=>e.label!=none)
    let ordered=if numeric{slots.bib_entries}else{entries.filter(e=>e.lang=="zh")+entries.filter(e=>e.lang!="zh")}
    for e in ordered{
      block(width:100%,above:5pt,below:5pt,breakable:true,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        par([#if numeric and e.label!=none{e.label;h(.5em)}#e.body])
      })
    }
  }
  if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")])}
}
