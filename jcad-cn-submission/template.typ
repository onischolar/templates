#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let face=zh-serif
  let serif=latin-serif
  let hei=latin-sans.slice(0,-2)+zh-sans
  let units(a)=a.affiliation_list.map(u=>u.name).filter(u=>u!="").dedup()
  let registry=people.map(a=>a.affiliation_list).flatten();let uni=people.map(units).flatten().dedup()
  let middle(c,font:face,fs:9pt,weight:"regular",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(left,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let corresponding=people.find(a=>a.at("corresponding",default:false)==true)
  let men(en:false)={
    let nkey=if en{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(nkey,default:"")!="")
    if valid.len()>0{
      middle(valid.map(a=>{
        let ns=units(a).map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if uni.len()>1 and ns.len()>0{super(ns.join(",")+")")}#if corresponding!=none and a==corresponding and a!=people.first(){super("*")}]
      }).join(if en{", "}else{"，"}),font:if en{serif}else{zh-fangsong},fs:if en{10.5pt}else{14pt},lead:6.15pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let r=registry.find(t=>t.name==u and t.at("name_en",default:"")!="")
        let e=if en{if r==none{""}else{r.name_en}}else{u}
        if e not in (none,""){
          let digits=e.match(regex("[0-9]{4,8}$"))
          let addr=if en and digits!=none{[#emph(e.slice(0,digits.start))#digits.text]}else if en{emph(e)}else{e}
          [#if uni.len()>1{super(str(i + 1)+")")} (#addr)]
        }
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle(lines.join(linebreak()),font:if en{serif}else{face},fs:8pt,lead:5.65pt)}
      if not en{
        let person=if corresponding==none{people.first()}else{corresponding}
        let email=person.at("email",default:"")
        if email!=""{middle([(#email)],font:serif,fs:8pt,lead:5.65pt)}
        else if p("email_note")!=""{middle(p("email_note"),fs:8pt,lead:5.65pt)}
      }
    }
  }
  let note(k,label)=if p(k)!=""{[#label#p(k)]}
  let issue(k,prefix,suffix)=if g(k)!=""{[#prefix#g(k)#suffix]}else{[]}
  let header=context{
    let n=here().page()
    counter(footnote).update(0)
    let name=[计算机辅助设计与图形学学报]
    let vol=[#issue("volume",[第],[卷]) #issue("issue",[第],[期])]
    let short=if g("short_title")!=""{g("short_title")}else{meta.title}
    let run=if people.len()>0{[#people.first().name#if people.len()>1{[，等]}：#short]}else{short}
    set text(font:face,size:8.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if n==1{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),vol,name,[#issue("volume",[Vol. ],[]) #issue("issue",[No. ],[])])
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),g("issue_date"),text("Journal of Computer-Aided Design & Computer Graphics",font:serif,size:8.5pt),[])
    }else if calc.even(n){
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),str(n),name,issue("volume",[第],[卷]))
    }else{
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),issue("issue",[第],[期]),run,str(n))
    }
    line(length:100%,stroke:.5pt)
  }
  let foot()={
    set text(font:face,size:8pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:17pt,all:true),leading:7.4pt,spacing:7.4pt,justify:true)
    let vals=(note("received",[收稿日期：]),note("revised",[修回日期：])).filter(x=>x!=none)
    if vals.len()>0{vals.join(h(2em));parbreak()}
    if p("funding")!=""{[基金项目：#p("funding")];parbreak()}
    if not blind{s("biography")}
  }
  let paragraph(c,en:false,ins:0pt,space:5pt)=block(width:100%,breakable:true,below:space,{
    set text(font:if en{serif}else{face},size:if en{10pt}else{8.5pt},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ins,all:true),leading:if en{7pt}else{9.75pt},spacing:7pt,justify:true)
    c
  })
  let front()={
    v(4pt)
    block(width:100%,text(meta.title,font:hei,size:16pt,weight:"bold"))
    if people.len()>0{v(5pt);men()}
    v(5pt)
    if s("abstract")!=[]{pad(left:17pt,right:17pt,paragraph([#strong[摘  要：]#s("abstract")]))}
    if meta.keywords_list.len()>0{pad(left:17pt,right:17pt,paragraph([#strong[关键词：]#meta.keywords_list.join("；")]))}
    if g("clc")!="" or g("doi")!=""{pad(left:17pt,paragraph([#if g("clc")!=""{[#strong[中图法分类号：]#g("clc")]} #h(2em) #if g("doi")!=""{[#strong[DOI：]#g("doi")]}]))}
    if g("title_en")!=""{v(9pt);block(width:100%,text(g("title_en"),font:serif,size:13.5pt,weight:"bold"))}
    if people.any(a=>a.at("name_en",default:"")!=""){v(4pt);men(en:true)}
    v(6pt)
    if s("abstract-en")!=[]{pad(left:11pt,right:11pt,paragraph([#strong[Abstract: ]#s("abstract-en")],en:true))}
    if meta.keywords_en_list.len()>0{pad(left:11pt,right:11pt,paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ")],en:true))}
    v(6pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  let foot-h=measure(block(width:480.25pt,foot())).height
  let under=foot-h>0pt and foot-h < 150pt
  set page(width:570.95pt,height:780pt,columns:2,margin:(left:45.35pt,right:45.35pt,top:61.15pt,bottom:22pt),
    header:header,header-ascent:6pt)
  set columns(gutter:31.2pt)
  set text(font:face,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:9.3pt,spacing:9.3pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let d=it.level
    let f=if d <=2{hei}else{face}
    let nums=counter(heading).at(it.location())
    let prefix=if it.numbering!=none and nums.first()>0{[#numbering(it.numbering,..nums)#h(.65em)]}else{[]}
    set par(first-line-indent:0pt,leading:5.65pt,spacing:5.65pt,justify:false)
    if d==1 and it.body in ([引言],[绪论],[前言],[Introduction]) and nums==(1,){
      counter(heading).update(0)
    }else{block(width:100%,sticky:true,above:if d==1{6pt}else{0pt},below:if d==1{6pt}else{0pt},
      text([#prefix#it.body],size:if d==1{11.5pt}else if d==2{10.5pt}else{10pt},font:f,weight:if d <=2{"bold"}else{"regular"}))}
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption.where(position:top):set text(weight:"bold")
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>{
      show regex("^\\([a-z]\\)"):r=>r.text.slice(1,2)+"."
      set text(size:8pt)
      b
    }
    f
  }
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:8pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show table:t=>{
    let hdr=t.children.at(0,default:none)
    if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set footnote(numbering:n=>numbering("①",n))
  show footnote: f=>context{
    let pos=f.location()
    let idx=query(footnote).position(x=>x.location()==pos)
    let tag=label("jcad-note-"+str(if idx==none{0}else{idx}))
    let order=counter(footnote).at(pos).first()
    let mark=numbering("①",calc.max(1,order))
    link(tag,super(mark))
    place(bottom+left,scope:"parent",float:true,clearance:4pt,block(width:100%,{
      set text(font:face,size:8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7.4pt,spacing:7.4pt,justify:true)
      if order==1{line(length:29mm,stroke:.5pt);v(2pt)}
      [#metadata(none)#tag]
      [#link(pos,mark) #f.body]
    }))
  }
  set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let theorem=(Theorem:"定理",Definition:"定义",Lemma:"引理",Proof:"证明",Proposition:"命题",Corollary:"推论",Algorithm:"算法")
  show figure.where(kind:"theorem").or(figure.where(kind:"definition"),figure.where(kind:"lemma"),figure.where(kind:"proof"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"algorithm")):it=>{
    show regex("^(Theorem|Definition|Lemma|Proof|Proposition|Corollary|Algorithm)"):t=>text(theorem.at(t.text),font:hei,weight:"bold")
    it
  }
  if measure(front(),width:480.25pt).height < 510pt{
    place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))
  }else{set page(columns:1);front()}
  if under{place(bottom,scope:"parent",float:true,clearance:6pt,block(width:100%,{line(length:29mm,stroke:.5pt);v(3pt);foot()}))}
  slots.body
  if not blind and s("acknowledgements")!=[]{block(sticky:true,middle([致谢],font:hei,fs:14pt,weight:"bold"));s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none)
    render-bib(slots.at("bib_manual", default: none), size:8pt, leading:5pt, entry-spacing:5pt, hanging-indent:6.3mm)
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:5pt,{
        set text(font:face,size:8pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if s("appendix")!=[]{
    let items=s("appendix").at("children",default:(s("appendix"),))
    let is-top(x)=x.func()==heading and x.depth==1
    let material(x)=repr(x)!="[]" and repr(x.func()) not in ("space","context","parbreak","linebreak")
    let first-material=items.position(material)
    let splits=items.enumerate().filter(((i,h))=>first-material!=none and i>first-material and is-top(h)).map(q=>q.first())+(items.len(),)
    counter(heading).update(0)
    set heading(numbering:"A.1")
    for (i,e) in splits.enumerate(){
      let piece=items.slice(if i==0{0}else{splits.at(i - 1)},e)
      let letter=numbering("A",i + 1); let label(n)=[#letter#n]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:label)
      show figure.where(kind:table):set figure(numbering:label)
      set math.equation(numbering:n=>[(#label(n))])
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:6pt,below:6pt,
        text([附录 #letter #it.body],font:hei,size:12pt,weight:"bold"))
      if not piece.any(is-top){heading(numbering:none)[]}
      piece.join()
    }
  }
  if foot-h>0pt and not under{foot()}
}
