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
  let size=9.4pt
  let pitch=15.9pt
  let lead=pitch - size
  let width=170mm
  let gutter=7mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.25*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:8.2pt,counter(page).display()))
  let frame=(paper:"a4",margin:(x:20mm,y:24mm),header:none,footer-descent:10mm,numbering:none,footer:folio)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if l.dest in native{l.body}else{l}
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  set footnote(numbering:"[1]")
  show figure.where(scope:"parent"):f=>{
  show footnote:n=>[#metadata(n.location()) <asb-float-note>#n]
  f
 }
 show footnote:n=>context{
    let i=query(selector(<asb-note>).before(here(),inclusive:false)).len()+1
    [#metadata((i,flatten(n.body),n.location()))<asb-note>#if query(<asb-float-note>).any(x=>x.value==n.location()){super("["+str(i)+"]")}else{super(link(label("asb-note-"+str(i)),[#("["+str(i)+"]")]))}]
  }
  let us=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).dedup()
  let getunit(n)=authors.map(a=>a.affiliation_list).flatten().find(u=>u.name==n)
  let loc=g("unit_locations").split("\n")
  let loc-en=g("unit_locations_en").split("\n")
  let anum(a)=a.affiliation_list.map(u=>us.position(n=>n==u.name)+1).dedup().map(str).join(",")
  let people(en:false)=authors.map(a=>{
    let nm=if en and a.at("name_en",default:"") not in (none,""){a.name_en}else{a.name}
    [#nm#if us.len()>1 and anum(a)!=""{super(anum(a))}]
  }).join("　")
  let unit-lines(en:false)={
    let names=us.enumerate().map(((i,n))=>{
      let item=getunit(n)
      let val=if en{item.at("name_en",default:"")}else{n}
      let val=if val in (none,""){n}else{val}
      let town=if en{loc-en.at(i,default:"")}else{loc.at(i,default:"")}
      [#if us.len()>1{[#(i+1). ]}#val#if town!=""{if en{[, #town]}else{[，#town]}}]
    })
    if names.len()>0{
      for (i,n) in names.enumerate(){
        row([#if i==0{[（]}#n#if i==names.len()-1{[）]}else if en{[;]}else{[；]}],fs:9.4pt,font:if en{latin-serif}else{zh-kai},where:center,gap:lead)
      }
    }
  }
  let summary=block(width:100%,{
    if has("abstract"){row([#text(font:zh-sans)[摘要：]#s("abstract")],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
    if g("clc")!=""{row([#text(font:zh-sans)[中图分类号：]#g("clc")],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
    if not blind{
      if g("author_bio")!=""{row([#text(font:zh-sans)[作者简介：]#g("author_bio")],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
      let mails=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name：#a.email]).join("；")
      if g("contact")!="" or mails not in (none,[], "", " "){row([#text(font:zh-sans)[联系方式：]#g("contact")#if mails not in (none,[], ""){[ #mails]}],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
      if g("funding")!=""{row([#text(font:zh-sans)[基金项目：]#g("funding")],fs:8.9pt,font:zh-fangsong,gap:0pt,indent:2em)}
    }
  })
  let double-rule=block(width:100%,above:0pt,below:0pt,stack(dir:ttb,spacing:1.2pt,line(length:100%,stroke:.3pt),line(length:100%,stroke:.3pt)))
  let front=block(width:100%,{
    v(58pt)
    row(meta.title,fs:25.8pt,font:zh-sans,where:center,gap:8pt)
    if g("subtitle")!=""{row([——#g("subtitle")],fs:13.1pt,font:zh-sans,where:center,gap:14pt)}
    if authors.len()>0{row(people(),fs:13.1pt,font:face,where:center,gap:12pt);unit-lines()}
    if has("abstract") or meta.keywords_list.len()>0 or g("clc")!="" or (not blind and (g("author_bio")!="" or g("funding")!="" or g("contact")!="" or authors.any(a=>a.at("email",default:"") not in (none,"")))){
      v(15pt)
      pad(x:20pt,{double-rule;v(8pt);summary;v(8pt);double-rule})
    }
  })
  context{
    if measure(front,width:width).height>500pt{
      set page(..frame,columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:19pt,front)}
  }
  let nfmt(..ns)=ns.pos().map(str).join(".")
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.8em)]}
    block(width:100%,above:if h.level==1{pitch}else{lead},below:if h.level==1{pitch}else{lead},sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      pad(left:2em,text(font:if h.level==1{zh-sans}else{face},size:if h.level==1{11.2pt}else{size},weight:"regular",[#n#h.body]))
    })
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:8.2pt,font:zh-sans)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:table):f=>context{
    show footnote:n=>if f.scope=="parent" and f.placement!=none{[#metadata(n.location()) <asb-float-note>#n]}else{n}
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:.35pt)
    show table:set text(size:8.2pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("asb-table-start-"+str(no))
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
        let next=pos.page>first.page or (page.columns>1 and f.scope!="parent" and first.x < 105mm and pos.x > 105mm)
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:8.2pt)[续表 #no])))}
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
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,content)}else{content}
    }
  }

  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  // End all two-column content; the original notes/English tail is full width.
  context{
    let floats=query(<asb-float-note>).map(x=>x.value)
    let notes=query(<asb-note>).filter(x=>x.value.at(2) not in floats)
    let manual=slots.at("bib_manual", default: none)
    if notes.len()>0 or manual not in (none,[],[ ]) or has("abstract-en") or g("title_en")!="" or meta.keywords_en_list.len()>0 or (not blind and has("acknowledgements")){
      set page(..frame,columns:1)
      if notes.len()>0 or manual not in (none,[],[ ]){
        block(sticky:true,row([注释与参考文献],fs:9.7pt,font:zh-sans,gap:lead,indent:2em))
        for n in notes{
        let (number,body,_)=n.value
        let i=number - 1
          block(width:100%,above:3pt,below:3pt,breakable:true,{
            set text(font:face,size:8.2pt,top-edge:8.2pt,bottom-edge:0pt)
            set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
            [#link(n.location(),"["+str(i+1)+"]")#h(.35em)#body#label("asb-note-"+str(i+1))]
          })
        }
        if manual not in (none,[],[ ]){render-bib(manual,size:8.2pt,leading:6pt,entry-spacing:6pt,hanging-indent:0pt)}
      }
      if has("abstract-en") or g("title_en")!="" or meta.keywords_en_list.len()>0{
        v(pitch)
        double-rule
        if g("title_en")!=""{row(g("title_en"),fs:13.1pt,font:latin-serif,weight:"bold",where:center,gap:10pt)}
        if authors.len()>0{row(people(en:true),fs:9.7pt,font:latin-serif,where:center,gap:10pt);unit-lines(en:true)}
        if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,fs:9.4pt,indent:2em,gap:lead)}
        if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,fs:9.4pt,indent:2em,gap:lead)}
      }
      if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")],fs:8.9pt,indent:2em)}
    }
  }
}
