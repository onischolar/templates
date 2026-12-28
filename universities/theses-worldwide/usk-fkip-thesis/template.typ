#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let ug=g("degree_type",d:"S1")=="S1"
  let work=if ug{"Skripsi"}else{"Tesis"}
  let qualification=if ug{"Sarjana Pendidikan"}else{"Magister Pendidikan"}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let year=g("year")
  let city=g("city",d:"Banda Aceh")
  let department=g("department")
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let fs=12pt
  let spacing=15.6pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:fs,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.7mm,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context if not page-here("unnumbered"){
    if not main(){align(center,counter(page).display("i"))}
    else if page-here("chapter-start"){align(center,counter(page).display("1"))}
  }
  let header()=context if main() and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),footer-descent:1.5cm,header-ascent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let faculty="FAKULTAS KEGURUAN DAN ILMU PENDIDIKAN"
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:40mm,height:40mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(40mm)}
  }
  let fields(..kv)=compact(grid(columns:(34mm,3mm,1fr),align:left+top,row-gutter:8pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let cover()={
    ctr(upper(meta.title),bold:true)
    v(1fr)
    ctr(work)
    v(9mm)
    ctr([diajukan untuk memenuhi sebagian#linebreak()syarat memperoleh gelar #qualification])
    v(1fr)
    logo()
    v(3mm)
    ctr([oleh])
    ctr([#upper(names)#linebreak()#id],bold:true)
    v(1fr)
    ctr([#if has(program){[PROGRAM STUDI #upper(program)#linebreak()]}#if has(department){[DEPARTEMEN #upper(department)#linebreak()]}#faculty#linebreak()UNIVERSITAS SYIAH KUALA#linebreak()BANDA ACEH#linebreak()#year],bold:true)
  }
  let oddnext()=next()
  metadata("unnumbered")
  cover()
  next()
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  show heading.where(level:1):set text(size:fs,weight:"bold")
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"bold")
  show heading.where(level:4):set text(size:fs,weight:"bold")
  show heading.where(level:5):set text(size:fs,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:1):set block(above:spacing,below:spacing,sticky:true)
  show heading.where(level:2):set block(above:spacing,below:spacing,sticky:true)
  let front(c,listed:true)= {show heading:set align(center);heading(level:1,numbering:none,outlined:listed,c)}
  let examiners=if named{lines(g("committee"))}else{()}
  let signed-field(value)={for (i,x) in value.split(";").enumerate(){if i>0{linebreak()};x}}
  let person(label,value)=compact([#label#v(12mm)#signed-field(value)])
  let original()={
    front([PERNYATAAN ORISINALITAS])
    if has(s("originality")){s("originality")}else{[Saya menyatakan bahwa #work yang berjudul “#meta.title” benar karya saya sendiri, bukan jiplakan atau plagiat karya orang lain. Jika suatu saat terbukti bahwa saya melakukan penjiplakan atau plagiasi, saya bersedia menanggung segala risikonya.]}
    v(8mm)
    align(right,block(width:57%,compact([#city, #g("approval_date")#linebreak()Yang membuat pernyataan,#v(12mm)#rect(width:24mm,height:12mm,stroke:.5pt,inset:2pt)[Materai#linebreak()10000] #v(8mm)#names#linebreak()NPM #id])))
    next()
  }
  let approve(exam:false)={
    front(if exam{[HALAMAN PERSETUJUAN PENGUJI]}else{[HALAMAN PENGESAHAN]})
    if exam{
      compact([#work #names dengan judul #meta.title telah dipertahankan di depan tim penguji pada tanggal #g("approval_date").])
      for (i,n) in examiners.enumerate(){align(right,block(width:50%,person([Penguji #numbering("I",i+1)],n)));v(3mm)}
      s("examination")
      ctr([disetujui,])
      compact(grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,person([Ketua#linebreak()Departemen #department],g("department_head")),person([Koordinator Program Studi],g("program_head"))))
    }else{
      fields(([Judul],meta.title),([Nama],names),([NPM.],id),([Program Studi],program))
      v(8mm)
      ctr([Darussalam, #g("approval_date")])
      v(6mm)
      ctr([Disetujui oleh Pembimbing])
      compact(grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,person([Pembimbing I],advisors.at(0,default:"")),person([Pembimbing II],advisors.at(1,default:""))))
      if advisors.len()>2{for n in advisors.slice(2){compact(person([Pembimbing],n))}}
      s("approval")
      ctr([Disahkan oleh,])
      compact(grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,person([Dekan#linebreak()Fakultas Keguruan dan Ilmu Pendidikan#linebreak()Universitas Syiah Kuala,],g("director")),person([Ketua#linebreak()Departemen #department],g("department_head"))))
    }
    next()
  }
  if named{
    if advisors.len()>0 or has(s("approval")){approve()}
    if examiners.len()>0 or has(s("examination")){approve(exam:true)}
    if has(s("originality")) or has(id){original()}
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");v(9mm);align(right,[#city, #g("approval_date")#v(12mm)#names]);next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if named{
        [#names#if has(year){[. (#year)]}. #if en and has(g("title_en")){g("title_en")}else{meta.title}. [#work. Universitas Syiah Kuala]. #if advisors.len()>0{if en{[Under direction of ]}else{[Dibawah bimbingan ]};advisors.map(x=>x.split(";").first()).join(", ");[.]}]
        parbreak()
        v(single+fs)
      }
      if en{emph(a)}else{a}
      parbreak()
      v(single+fs)
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #if en{emph(k.join(", "))}else{k.join(", ")}]}
      next()
    }
  }
  summary()
  summary(en:true)
  context if query(heading.where(outlined:true)).len()>0 {
    front([DAFTAR ISI])
    compact({
      set par(leading:single,spacing:single)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:single,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else if x.body==[HALAMAN PENGESAHAN]{[LEMBAR PENGESAHAN]}else if x.body==[HALAMAN PERSETUJUAN PENGUJI]{[LEMBAR PERSETUJUAN PENGUJI]}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:4)
    })
    oddnext()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=e.prefix();block(width:100%,above:0pt,below:single,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});oddnext()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  

  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:single)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let cap=[#c.supplement #num #c.body]
    block(width:100%,sticky:c.position==top,align(if c.position==top{left}else{center},{set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);if c.position==top{grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,[#c.supplement #num],c.body)}else{text(size:fs,cap)}}))
  }
  show figure:set block(above:spacing,below:spacing)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(align:left+top)
  show table.cell:set text(size:fs)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=140mm
    let opts=t.fields()
    let _=opts.remove("children")
    if equal{opts.insert("columns",(1fr,)*n)}
    opts.insert("inset",0pt)
    opts.insert("align",(_,y)=>if y<=1{center+top}else{left+top})
    opts.insert("stroke",(_,y)=>if y==1{(top:.5pt,bottom:.45pt)}else{none})
    let cap=context{
      if here().page()>f.location().page(){
        let num=f.caption.counter.at(f.location()).first()
        let chap=counter(heading).at(f.location()).first()
        let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
        let prefix=if appendix{numbering("A",chap)+"."}else{str(chap)+"."}
        block(width:100%,above:0pt,below:0pt,inset:(bottom:6pt),align(left,compact([Tabel #prefix#num (lanjutan)])))
      }
    }
    let new-header=table.header(table.cell(colspan:n,inset:0pt,stroke:none,cap),..hd.children)
    let rest=children.slice(1)
    let closing=block(height:4pt)
    let rows=if children.any(c=>c.func()==table.footer){rest}else{rest+(table.footer(repeat:false,table.cell(colspan:n,inset:0pt,stroke:(top:.5pt),closing)),)}
    show table.cell:c=>if c.y==0 or c.body==closing{c.body}else{block(width:100%,inset:2pt,align(if c.y==1{center+top}else{left+top},c.body))}
    block(width:100%,breakable:true,[
      #if p.above{p.captions;v(f.gap,weak:true)}
      #align(center,table(..opts,new-header,..rows))
      #if not p.above{v(f.gap,weak:true);p.captions}
      #if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
      #p.footnotes
    ])
  }
  set math.equation(numbering:n=>[(#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  set enum(numbering:"1.a.")
  show list:l=>enum(numbering:"1.a.",tight:l.tight,..l.children.map(c=>c.body))

  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:fs)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>upper(h)
    
    show heading.where(level:2):set heading(supplement:[Subbab])
    show heading.where(level:2):set block(above:43.2pt,below:spacing,sticky:true)
    show heading.where(level:3):set heading(supplement:[Subbab])
    show heading.where(level:4):set heading(supplement:[Subbab])
    show heading.where(level:5):set heading(supplement:[Subbab])
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first()) ]}else{if n.len()<=4{numbering("1.1",..n)}else{numbering("a",n.last())}}},supplement:[Bab])
    show heading.where(level:3):hd=>[#h(-4.7mm)#strong[#context counter(heading).display(hd.numbering) #hd.body.]#h(.35em)]
    show heading.where(level:4):hd=>[#h(-4.7mm)#strong[#context counter(heading).display(hd.numbering) #hd.body.]#h(.35em)]
    show heading.where(level:5):hd=>[#h(-4.7mm)#strong[#context counter(heading).display(hd.numbering) #hd.body.]#h(.35em)]
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let parts(content)={
      let nodes=if content.has("children"){content.children}else{(content,)}
      let groups=()
      let h=none
      let lead=()
      let payload=()
      let blank(n)=n in ([],[ ]) or n.func()==parbreak
      let positional=(context []).func()
      for e in nodes{
        if top(e){
          let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
          let marker=if k!=none and k.last().func()==positional{payload.slice(k.first())}else{()}
          if marker.len()>0{payload=payload.slice(0,k.first())}
          if h!=none or payload.any(x=>not blank(x)){groups.push((h,lead,payload));payload=()}
          else{payload=()}
          h=e
          lead=marker
        }else{payload.push(e)}
      }
      if h!=none or payload.len()>0{groups.push((h,lead,payload))}
      groups
    }
    for (i,(entry,lead,payload)) in parts(s("body")).enumerate(){
      if entry!=none{
        if i>0{oddnext()}
        metadata("chapter-start")
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        lead.join()
        entry
      }
      oni-run-in-headings(payload.join(),levels:(3,4,5))
    }
  }
  if has(s("bibliography")){oddnext();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:fs,leading:single,hanging-indent:12.7mm,entry-spacing:single)}else if has(s("bib_manual")){oddnext();metadata("chapter-start");front([DAFTAR PUSTAKA]);compact(s("bib_manual"))}
  
  if has(s("appendix")){
    oddnext()
    metadata("appendix-start")

    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{oddnext();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  
}
