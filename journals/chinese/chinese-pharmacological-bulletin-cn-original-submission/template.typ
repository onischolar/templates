#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let plain(c,fs:10.5pt,pitch:18pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let registry=authors.map(a=>a.affiliation_list).flatten()
  let units(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)=if authors.len()>0{
    let nn=if en{"name_en"}else{"name"}
    let nnames=authors.enumerate().map(((i,a))=>{
      let n=a.at(nn,default:"")
      let ix=units(a).dedup().map(u=>str(us.position(x=>x==u)+1))
      let mark=if us.len()>1{ix.join(",")}else{""}
      if n!=""{
        let nice=if en and a.name.contains(regex("[\\p{Han}]")) and n.contains(" "){
          let p=n.split(" ");upper(p.first())+" "+p.slice(1).join(" ")
        }else{n}
        [#nice#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if nnames.len()>0{plain(nnames.join(if en{", "}else{"，"}),font:cn,edge:center)}
    let bands=us.enumerate().map(((i,u))=>{
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let val=if not en{u}else if provided!=none{provided.name_en}else{""}
      if val not in ("",none){[#if us.len()>1{[#(i+1). ]}#val]}
    }).filter(x=>x!=none)
    if bands.len()>0{plain([(#bands.join(if en{"; "}else{"；"}))],edge:center,font:if en{latin-serif}else{kai},style:if en{"italic"}else{"normal"})}
  }
  let abstract(en:false)={
    let datum=s(if en{"abstract-en"}else{"abstract"})
    let a=("objective","methods","results","conclusions").zip(if en{
      ("Objective","Methods","Results","Conclusion")
    }else{("目的","方法","结果","结论")}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[ #strong(label)#h(.55em)#c ]}
    }).filter(x=>x!=none)
    let body=if a.len()>0{a.join([ ])}else{datum}
    if body!=[]{plain([#strong(if en{[Abstract: ]}else{[摘要：]})#body])}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,header:none,footer:none)
  let fs=10.5pt
  let step=18pt
  set text(font:cn,size:fs,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:step - fs,spacing:step - fs,first-line-indent:(amount:fs*2,all:true),justify:true)
  set footnote.entry(separator:line(length:10em,stroke:.5pt),indent:0pt)
  show footnote.entry:set text(font:cn,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let notes=if blind{()}else{(
    ([收稿日期：],"received_date"),([修回日期：],"revision_date"),([基金项目：],"funding"),([作者简介：],"biography"),([通信作者：],"contact")
  ).filter(((_,k))=>m(k)!="")}
  let special=if notes.len()>0{footnote(numbering:_=>[],notes.map(((lab,k))=>[#lab#m(k)]).join(linebreak()))}
  plain([#meta.title#special],fs:18pt,pitch:27pt,weight:"bold",edge:center)
  if notes.len()>0{counter(footnote).update(0)}
  bylines()
  note([中图分类号：],"clc")
  abstract()
  if meta.keywords_list.len()>0{plain([#text[关键词：]#meta.keywords_list.join("；")])}
  let english()={
    if m("title_en")!=""{v(6pt);plain(m("title_en"),font:hei,fs:16pt,pitch:22pt,weight:"bold",edge:center)}
    bylines(en:true)
    abstract(en:true)
    if meta.keywords_en_list.len()>0{plain([#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
  }
  english()
  if s("abstract")!=[] or s("abstract-en")!=[]{v(6pt)}
  let body=slots.body
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([前言],[绪论],[引言],[Introduction])
  let sec-number(..a)={
    let p=a.pos();let n=p.first() - if intro{1}else{0}
    if intro and p.len()==1 and n==0{[]}
    else{numbering("1.1",n,..p.slice(1))}
  }
  set heading(numbering:sec-number)
  show heading:t=>context {
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    let fmt=if t.depth<=2{hei}else if t.depth==3{kai}else{cn}
    if not (intro and t.depth==1 and t.body==first.body){
      let next=query(selector(heading).after(t.location())).first(default:none)
      if t.depth==2 and (next==none or next.depth<=2){
        [#text([#n#h(1em)#t.body],font:hei,weight:"bold")#h(1em)]
      }else{block(sticky:true,above:if t.depth==1{7pt}else{4pt},below:3pt,
        plain([#if n!=[]{[#text(n,font:hei,weight:"bold")#h(1em)]}#text(t.body,font:fmt,weight:if t.depth<=2{"bold"}else{"regular"})]))}
    }
  }
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.45pt)},inset:(x:2.2pt,y:2.4pt),align:center)
  show table:set text(size:fs,font:cn)
  show table:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  let records(k,n)=m(k).split("
").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show figure.where(kind:image):set block(breakable:true)
  show figure.where(kind:image):f=>{
    show grid:g=>block(breakable:false,sticky:true,g)
    show figure.caption.where(position:bottom):c=>context block(width:100%,breakable:true,{
      for r in records("figure_notes",num(f)){plain(r.last(),edge:center)}
      show block.where(above:.35em):v=>if v.body.func()==align{v} else{
        plain([Fig. #num(f) #v.body],edge:center)
      }
      c
    })
    f
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let t=p.body
    let shown=t
    if t.func()==table{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let count=head.children.len()
        let rest=t.children.slice(1)
        let numeric=x=>{
          let raw(v)=if v.func()==text{v.text}else if v.has("body"){raw(v.body)}else if v.has("children"){v.children.map(raw).join("")}else{""}
          raw(x).match(regex("^([−+\\-]?[0-9]+)([.][0-9]+)?([%‰])?$"))
        }
        let aligned=if rest.len()>0{
          rest.enumerate().map(((i,x))=>{
            let col=calc.rem(i,count)
            let vals=rest.enumerate().filter(((j,_))=>calc.rem(j,count)==col).map(((_,v))=>numeric(v))
            if count>0 and vals.all(v=>v!=none){
              let part(v,i)=v.captures.at(i,default:none)
              let txt(v,i)=if part(v,i)==none{""}else{part(v,i)}
              let hit=numeric(x)
              context {
                let w=calc.max(..vals.map(v=>measure(txt(v,0)).width))
                let u=calc.max(..vals.map(v=>measure(txt(v,1)+txt(v,2)).width))
                box(width:w+u,[#box(width:w)[#align(right,txt(hit,0))]#box(width:u)[#align(left,[#txt(hit,1)#txt(hit,2)])]])
              }
            }else{x}
          })
        }else{rest}
        shown=table(columns:t.columns,align:t.at("align",default:center),inset:t.at("inset",default:(x:2.2pt,y:2.4pt)),stroke:t.at("stroke",default:(_,y)=>if y==0{(top:.8pt,bottom:.45pt)}),table.header(..head.children),..aligned)
      }
    }
    let whole=block(breakable:true,{
      p.caption
      if p.translated!=none{block(sticky:true,plain([Table #num(f) #p.translated],edge:center))}
      shown
      if p.note!=none{plain(p.note,edge:center)}
      p.footnotes
      for r in records("table_notes",num(f)){plain(r.last(),edge:center)}
    })
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  oni-run-in-headings(body,levels:(2,))
  if s("appendix")!=[]{render-appendix(s("appendix"))}
  if not blind and s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")],font:kai)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true,plain([参考文献],font:kai,edge:center))
    let records=m("reference_translation").split("\n").map(l=>l.split("｜")).filter(v=>v.len()==2 and v.last()!="")
    ({render-bib(slots.at("bib_manual", default: none), leading:step - fs, entry-spacing:step - fs);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries.map(e=>{
      let normalized=records.find(v=>v.first()==e.key)
      if e.lang=="zh" and normalized!=none{e.insert("body",[#e.body#linebreak()#text(normalized.last(),font:latin-serif)])}
      e
    }),leading:step - fs,entry-spacing:step - fs)}})
  }
}
